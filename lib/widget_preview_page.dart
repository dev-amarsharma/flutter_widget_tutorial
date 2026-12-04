import 'dart:convert';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_highlight/flutter_highlight.dart';
import 'package:flutter_highlight/themes/atom-one-dark.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:markdown/markdown.dart' as md;

import 'models/quiz_question.dart';
import 'models/topic_manifest.dart';
import 'screens/code_playground_screen.dart';
import 'screens/paywall_screen.dart';
import 'screens/quiz_screen.dart' show QuizScreen, QuizResult;
import 'services/analytics_service.dart';
import 'services/app_config_service.dart';
import 'services/app_share_service.dart';
import 'services/interstitial_ad_service.dart';
import 'services/performance_service.dart';
import 'services/premium_access.dart';
import 'services/purchase_service.dart';
import 'services/rewarded_ad_service.dart';
import 'services/topics_manifest_repository.dart';
import 'theme/branch_style.dart';
import 'theme/glow_theme.dart';
import 'widgets/banner_ad_widget.dart';
import 'widgets/glow_widgets.dart';
import 'widgets/pro_widgets.dart';
import 'widgets/rewards.dart';

class WidgetPreviewPage extends StatefulWidget {
  final String assetPath;
  final String? quizAssetPath;
  final String? topicId;
  final String? title;

  /// Base colour of the branch this lesson belongs to.
  final Color accent;
  final Future<void> Function(String assetPath, {String? topicId})
      onMarkAsRead;

  const WidgetPreviewPage({
    super.key,
    required this.assetPath,
    this.quizAssetPath,
    this.topicId,
    this.title,
    this.accent = GlowColors.glow,
    required this.onMarkAsRead,
  });

  @override
  State<WidgetPreviewPage> createState() => _WidgetPreviewPageState();
}

class _WidgetPreviewPageState extends State<WidgetPreviewPage> {
  String? _markdownData;
  bool _hasQuiz = false;
  TopicMetadata? _topicMetadata;
  List<TopicMetadata> _prerequisiteTopics = const [];
  List<TopicMetadata> _relatedTopics = const [];
  bool _adShownAtStart = false;

  @override
  void initState() {
    super.initState();
    purchaseService.isPro.addListener(_onProChanged);
    _loadTopicMetadata();
    _loadMarkdown();
    _checkQuizExists();
    // Track navigation for interstitial ad
    interstitialAdService.handleWidgetPageNavigation();
    // Load rewarded ad
    rewardedAdService.loadRewardedAd();
    analyticsService.logLessonOpened(
      widget.topicId ?? widget.assetPath,
      widget.title ?? widget.assetPath,
    );
    analyticsService.logScreenView('lesson_detail');
  }

  Future<void> _loadTopicMetadata() async {
    TopicMetadata? topic;
    if (widget.topicId != null) {
      topic = await topicsManifestRepository.findTopicById(widget.topicId!);
    } else {
      topic = await topicsManifestRepository
          .findTopicByLessonAsset(widget.assetPath);
    }

    final prerequisiteTopics = topic == null
        ? const <TopicMetadata>[]
        : await topicsManifestRepository.findTopicsByIds(topic.prerequisites);
    final relatedTopics = topic == null
        ? const <TopicMetadata>[]
        : await topicsManifestRepository.findTopicsByIds(topic.relatedTopicIds);

    if (!mounted) return;
    setState(() {
      _topicMetadata = topic;
      _prerequisiteTopics = prerequisiteTopics;
      _relatedTopics = relatedTopics;
    });
    await _checkQuizExists();
  }

  Future<void> _loadMarkdown() async {
    try {
      final data = await rootBundle.loadString(widget.assetPath);
      if (mounted) setState(() => _markdownData = data);
    } catch (e) {
      if (mounted) {
        setState(() => _markdownData = 'Error loading ${widget.assetPath}');
      }
    }
  }

  Future<void> _checkQuizExists() async {
    try {
      // Try to load the quiz file to check if it exists
      await rootBundle.loadString(_resolvedQuizAssetPath);
      if (mounted) setState(() => _hasQuiz = true);
    } catch (e) {
      if (mounted) setState(() => _hasQuiz = false);
    }
  }

  String get _resolvedQuizAssetPath {
    return widget.quizAssetPath ??
        _topicMetadata?.quizAsset ??
        '${widget.assetPath.replaceAll('.md', '')}_quiz.json';
  }

  String? get _topicId => widget.topicId ?? _topicMetadata?.id;

  /// True when this is a Pro lesson and the user has no Pro plan: only the
  /// opening of the lesson is shown.
  bool get _locked => premiumAccess.isTopicLocked(
        topicId: _topicId,
        assetPath: widget.assetPath,
      );

  /// Earlier lessons that must be finished before this one opens. Pro
  /// lessons show their Pro preview instead, so this is empty for them.
  List<String> get _missingPrerequisites => _locked
      ? const []
      : premiumAccess.missingPrerequisites(
          topicId: _topicId,
          assetPath: widget.assetPath,
        );

  bool get _orderLocked => _missingPrerequisites.isNotEmpty;

  /// The lessons to finish first, in order, once their details are loaded.
  List<TopicMetadata> get _lessonsToFinish {
    final missing = _missingPrerequisites;
    return [
      for (final id in missing)
        ..._prerequisiteTopics.where((t) => t.id == id),
    ];
  }

  void _onProChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    purchaseService.isPro.removeListener(_onProChanged);
    super.dispose();
  }

  Future<void> _unlock() async {
    final title = widget.title ?? _topicMetadata?.title;
    await showPaywall(
      context,
      trigger: PaywallTrigger.lesson,
      lockedTitle: title,
    );
  }

  void _toast(String message, {IconData? icon, Color color = GlowColors.pink}) {
    showGlowToast(
      context,
      message: message,
      icon: icon ?? Icons.info_outline_rounded,
      color: color,
    );
  }

  Future<void> _markRead() async {
    if (_locked) return _unlock();
    if (_orderLocked) return;
    final before = XpSnapshot();
    await widget.onMarkAsRead(widget.assetPath, topicId: _topicId);
    if (!mounted) return;
    setState(() {});
    await celebrateProgress(
      context,
      before,
      reason: 'Lesson complete',
      color: widget.accent,
    );
  }

  Future<void> _startQuiz() async {
    if (_locked) return _unlock();
    if (_orderLocked) return;
    // Check internet connection
    final connectivityResult = await Connectivity().checkConnectivity();
    if (connectivityResult.contains(ConnectivityResult.none)) {
      if (mounted) {
        _toast(
          'Please check your internet connection to attempt the quiz',
          icon: Icons.wifi_off_rounded,
        );
      }
      return;
    }

    if (!interstitialAdService.isAdReady && mounted) {
      _toast(
        'Preparing quiz ...',
        icon: Icons.hourglass_top_rounded,
        color: widget.accent,
      );
    }

    _adShownAtStart =
        await interstitialAdService.showInterstitialAd(forceLoad: true);

    // Small delay after ad dismissal to ensure smooth transition
    await Future.delayed(const Duration(milliseconds: 300));

    if (!mounted) return;
    _launchQuiz();
  }

  Future<void> _launchQuiz() async {
    try {
      final quizData = await rootBundle.loadString(_resolvedQuizAssetPath);
      final List<dynamic> jsonList = jsonDecode(quizData);
      final List<QuizQuestion> questions = QuizQuestion.fromJsonList(jsonList);

      if (questions.isEmpty) {
        if (mounted) _toast('No questions available in quiz file');
        return;
      }

      if (!mounted) return;

      final effectiveTitle = widget.title ?? _topicMetadata?.title;
      final result = await Navigator.of(context).push<QuizResult>(
        MaterialPageRoute(
          builder: (context) => QuizScreen(
            questions: questions,
            timerDurationSeconds: 30,
            adShownAtStart: _adShownAtStart,
            quizTitle: effectiveTitle,
            accent: widget.accent,
          ),
        ),
      );

      if (result != null && mounted) {
        final before = XpSnapshot();
        await performanceService.saveQuizScore(
          widget.assetPath,
          result.correctAnswers,
          result.totalQuestions,
          topicId: _topicId,
        );
        analyticsService.logQuizCompleted(
          topicId: widget.topicId ?? widget.assetPath,
          score: result.correctAnswers,
          totalQuestions: result.totalQuestions,
        );
        if (!mounted) return;
        setState(() {});
        await celebrateProgress(
          context,
          before,
          reason:
              'Quiz ${result.correctAnswers}/${result.totalQuestions} correct',
          color: widget.accent,
        );
      }
    } catch (e) {
      if (mounted) _toast('Error loading quiz: $e');
    }
  }

  Future<void> _openLesson({
    required String assetPath,
    String? quizAssetPath,
    String? topicId,
    String? title,
  }) async {
    await interstitialAdService.handleWidgetPageNavigation();
    if (!mounted) return;

    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => WidgetPreviewPage(
          assetPath: assetPath,
          quizAssetPath: quizAssetPath,
          topicId: topicId,
          title: title,
          accent: widget.accent,
          onMarkAsRead: widget.onMarkAsRead,
        ),
      ),
    );
    if (mounted) setState(() {});
  }

  Future<void> _openTopic(TopicMetadata topic) => _openLesson(
        assetPath: topic.lessonAsset,
        quizAssetPath: topic.quizAsset,
        topicId: topic.id,
        title: topic.title,
      );

  void _openPlayground() {
    requirePro(
      context,
      locked: premiumAccess.isPlaygroundLocked,
      trigger: PaywallTrigger.playground,
      action: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const CodePlaygroundScreen()),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final accent = widget.accent;
    final effectiveTitle = widget.title ??
        _topicMetadata?.title ??
        widget.assetPath.split('/').last.replaceAll('.md', '');
    final isRead = performanceService.isRead(
      topicId: _topicId,
      assetPath: widget.assetPath,
    );
    final quizScore = performanceService.getQuizScore(
      topicId: _topicId,
      assetPath: widget.assetPath,
    );

    final body = GlowText.body(
      size: 15,
      weight: FontWeight.w500,
      color: GlowColors.mist,
    );
    final styleSheet = MarkdownStyleSheet(
      h1: GlowText.title(size: 26),
      h2: GlowText.title(size: 21, color: accent),
      h3: GlowText.title(size: 18),
      h4: GlowText.title(size: 16),
      h5: GlowText.title(size: 15),
      h6: GlowText.title(size: 14),
      p: body,
      listBullet: body.copyWith(color: accent),
      strong: body.copyWith(fontWeight: FontWeight.w800),
      em: body.copyWith(fontStyle: FontStyle.italic),
      a: body.copyWith(
        color: GlowColors.cyan,
        decoration: TextDecoration.underline,
      ),
      code: const TextStyle(
        fontFamily: 'monospace',
        fontSize: 13,
        color: GlowColors.cyan,
        backgroundColor: Colors.transparent,
      ),
      codeblockPadding: EdgeInsets.zero,
      // The code block widget draws its own frame.
      codeblockDecoration: const BoxDecoration(),
      blockquote: body.copyWith(color: GlowColors.mistMuted),
      blockquotePadding: const EdgeInsets.all(12),
      blockquoteDecoration: BoxDecoration(
        color: accent.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border(left: BorderSide(color: accent, width: 3)),
      ),
      tableHead: body.copyWith(fontWeight: FontWeight.w800),
      tableBody: body.copyWith(fontSize: 14),
      tableBorder: TableBorder.all(color: GlowColors.border),
      tableCellsPadding: const EdgeInsets.all(8),
      horizontalRuleDecoration: const BoxDecoration(
        border: Border(top: BorderSide(color: GlowColors.border)),
      ),
      h1Padding: const EdgeInsets.only(top: 8),
      h2Padding: const EdgeInsets.only(top: 14),
      blockSpacing: 12,
    );

    return Scaffold(
      bottomNavigationBar: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildActionBar(isRead),
            const BannerAdWidget(),
          ],
        ),
      ),
      body: GlowBackground(
        accent: accent,
        child: SafeArea(
          bottom: false,
          child: CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(18, 14, 18, 0),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    Row(
                      children: [
                        GlowIconButton(
                          icon: Icons.chevron_left_rounded,
                          tooltip: 'Back',
                          onPressed: () => Navigator.of(context).maybePop(),
                        ),
                        const Spacer(),
                        if (isRead)
                          const Padding(
                            padding: EdgeInsets.only(right: 8),
                            child: GlowPill(
                              text: 'Completed',
                              icon: Icons.check_rounded,
                              color: GlowColors.glow,
                            ),
                          ),
                        GlowIconButton(
                          icon: Icons.code_rounded,
                          tooltip: 'Code playground',
                          color: accent,
                          onPressed: _openPlayground,
                        ),
                        const SizedBox(width: 8),
                        GlowIconButton(
                          icon: Icons.ios_share_rounded,
                          tooltip: 'Share app',
                          onPressed: () {
                            appShareService.shareApp(
                              context,
                              extraText: 'I am learning "$effectiveTitle" in '
                                  '${appConfigService.config.appName}.',
                            );
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    EntranceAnimation(
                      child: Text(
                        effectiveTitle,
                        style: GlowText.display(size: 30),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      isRead
                          ? quizScore == null
                              ? 'You have finished this lesson'
                              : 'Finished · best quiz score $quizScore%'
                          : _orderLocked
                              ? 'Locked · finish the earlier lessons first'
                          : 'Read to the end and claim '
                              '+${PerformanceService.xpPerLesson} XP',
                      style: GlowText.caption(size: 14),
                    ),
                    const SizedBox(height: 18),
                    if (_topicMetadata != null) ...[
                      EntranceAnimation(
                        index: 1,
                        child: _buildTopicOverview(),
                      ),
                      const SizedBox(height: 16),
                    ],
                  ]),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(18, 0, 18, 28),
                sliver: SliverToBoxAdapter(
                  child: _markdownData == null
                      ? Padding(
                          padding: const EdgeInsets.all(40),
                          child: Center(
                            child: CircularProgressIndicator(color: accent),
                          ),
                        )
                      : _orderLocked
                          ? EntranceAnimation(
                              index: 2,
                              child: _buildOrderLock(),
                            )
                      : EntranceAnimation(
                          index: 2,
                          child: Column(
                            children: [
                          GlassCard(
                            accent: accent,
                            padding: const EdgeInsets.fromLTRB(18, 14, 18, 20),
                            child: MarkdownBody(
                              data: _locked
                                  ? lessonPreview(_markdownData!)
                                  : _markdownData!,
                              styleSheet: styleSheet,
                              builders: {
                                'pre': _CodeBlockBuilder(accent: accent),
                              },
                              onTapLink: (text, href, title) {
                                if (href != null &&
                                    href.startsWith('assets/') &&
                                    href.endsWith('.md')) {
                                  _openLesson(assetPath: href);
                                } else if (href != null) {
                                  debugPrint('External link tapped: $href');
                                }
                              },
                            ),
                          ),
                          if (_locked) ...[
                            const SizedBox(height: 16),
                            ProLessonLockCard(onUnlock: _unlock),
                          ],
                            ],
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOrderLock() {
    final lessons = _lessonsToFinish;
    return GlassCard(
      accent: widget.accent,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconTile(
                icon: Icons.lock_rounded,
                color: widget.accent,
                filled: true,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  'Finish the earlier lessons first',
                  style: GlowText.title(size: 18),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            'This lesson builds on what comes before it. Complete these and '
            'it unlocks:',
            style: GlowText.caption(size: 13.5),
          ),
          const SizedBox(height: 12),
          for (final topic in lessons)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Pressable(
                onTap: () => _openTopic(topic),
                child: Container(
                  padding: const EdgeInsets.fromLTRB(12, 10, 10, 10),
                  decoration: BoxDecoration(
                    color: GlowColors.moss.withValues(alpha: 0.7),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: GlowColors.border),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.radio_button_unchecked_rounded,
                        size: 20,
                        color: GlowColors.mistMuted,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          topic.title,
                          style: GlowText.body(
                            size: 14.5,
                            weight: FontWeight.w700,
                          ),
                        ),
                      ),
                      if (premiumAccess.isTopicLocked(topicId: topic.id))
                        const Padding(
                          padding: EdgeInsets.only(right: 6),
                          child: ProBadge(compact: true),
                        ),
                      const Icon(
                        Icons.chevron_right_rounded,
                        color: GlowColors.mistMuted,
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildActionBar(bool isRead) {
    final accent = widget.accent;
    if (_orderLocked) {
      final lessons = _lessonsToFinish;
      return Container(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 10),
        decoration: BoxDecoration(
          color: GlowColors.deepNight.withValues(alpha: 0.95),
          border: const Border(top: BorderSide(color: GlowColors.border)),
        ),
        child: GlowButton(
          label: lessons.isEmpty
              ? 'Finish earlier lessons'
              : 'Start: ${lessons.first.title}',
          icon: Icons.arrow_forward_rounded,
          color: accent,
          onPressed: lessons.isEmpty ? null : () => _openTopic(lessons.first),
        ),
      );
    }
    if (_locked) {
      return Container(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 10),
        decoration: BoxDecoration(
          color: GlowColors.deepNight.withValues(alpha: 0.95),
          border: const Border(top: BorderSide(color: GlowColors.border)),
        ),
        child: GlowButton(
          label: 'Unlock with Pro',
          icon: Icons.workspace_premium_rounded,
          color: GlowColors.gold,
          onPressed: _unlock,
        ),
      );
    }
    final claimLabel = 'Claim +${PerformanceService.xpPerLesson} XP';
    final markButton = isRead
        ? const GhostButton(
            label: 'Completed',
            icon: Icons.verified_rounded,
            color: GlowColors.glow,
          )
        : _hasQuiz
            ? GhostButton(
                label: claimLabel,
                icon: Icons.bolt_rounded,
                color: GlowColors.gold,
                onPressed: _markRead,
              )
            : GlowButton(
                label: claimLabel,
                icon: Icons.bolt_rounded,
                color: accent,
                onPressed: _markRead,
              );

    return Container(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 10),
      decoration: BoxDecoration(
        color: GlowColors.deepNight.withValues(alpha: 0.95),
        border: const Border(top: BorderSide(color: GlowColors.border)),
      ),
      child: Row(
        children: [
          Expanded(child: markButton),
          if (_hasQuiz) ...[
            const SizedBox(width: 12),
            Expanded(
              child: GlowButton(
                label: 'Quiz',
                icon: Icons.sports_esports_rounded,
                color: accent,
                onPressed: _startQuiz,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTopicOverview() {
    final topic = _topicMetadata!;
    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              GlowPill(text: topic.level, color: levelColor(topic.level)),
              GlowPill(text: topic.category, color: widget.accent),
              GlowPill(text: topic.type, color: GlowColors.violet),
              GlowPill(
                text: '${topic.estimatedMinutes} min',
                icon: Icons.schedule_rounded,
                color: GlowColors.cyan,
              ),
            ],
          ),
          if (_prerequisiteTopics.isNotEmpty) ...[
            const SizedBox(height: 16),
            const SectionLabel('Before this'),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _prerequisiteTopics.map((prerequisite) {
                final isCompleted = performanceService.isRead(
                  topicId: prerequisite.id,
                  assetPath: prerequisite.lessonAsset,
                );
                return _buildTopicChip(
                  prerequisite,
                  isCompleted
                      ? Icons.check_circle_rounded
                      : Icons.lock_open_rounded,
                  isCompleted ? GlowColors.glow : GlowColors.gold,
                );
              }).toList(),
            ),
          ],
          if (_relatedTopics.isNotEmpty) ...[
            const SizedBox(height: 16),
            const SectionLabel('Related'),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _relatedTopics
                  .map(
                    (related) => _buildTopicChip(
                      related,
                      Icons.auto_stories_rounded,
                      GlowColors.cyan,
                    ),
                  )
                  .toList(),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTopicChip(TopicMetadata topic, IconData icon, Color color) {
    return Pressable(
      onTap: () => _openTopic(topic),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: GlowColors.deepNight.withValues(alpha: 0.4),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.35)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: color),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                topic.title,
                style: GlowText.caption(size: 13, color: GlowColors.mist),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CodeBlockBuilder extends MarkdownElementBuilder {
  final Color accent;
  _CodeBlockBuilder({required this.accent});

  @override
  Widget? visitElementAfter(md.Element element, TextStyle? preferredStyle) {
    var code = element.textContent;
    if (code.endsWith('\n')) code = code.substring(0, code.length - 1);

    String language = 'plaintext';
    if (element.children != null && element.children!.isNotEmpty) {
      final first = element.children!.first;
      if (first is md.Element) {
        final cls = first.attributes['class'];
        if (cls != null && cls.startsWith('language-')) {
          language = cls.replaceFirst('language-', '');
        }
      }
    }

    return _CopyableCodeBlock(code: code, language: language, accent: accent);
  }
}

/// Syntax highlighting on the app's own dark background.
final Map<String, TextStyle> _glowCodeTheme = {
  ...atomOneDarkTheme,
  'root': (atomOneDarkTheme['root'] ?? const TextStyle()).copyWith(
    backgroundColor: Colors.transparent,
    color: GlowColors.mist,
  ),
};

class _CopyableCodeBlock extends StatefulWidget {
  final String code;
  final String language;
  final Color accent;

  const _CopyableCodeBlock({
    required this.code,
    required this.language,
    required this.accent,
  });

  @override
  State<_CopyableCodeBlock> createState() => _CopyableCodeBlockState();
}

class _CopyableCodeBlockState extends State<_CopyableCodeBlock> {
  bool _copied = false;

  static const _webLanguages = {'html', 'css', 'js', 'javascript'};

  void _openPlayground(BuildContext context) {
    final lang = widget.language.toLowerCase();
    if (premiumAccess.isPlaygroundLocked) {
      showPaywall(context, trigger: PaywallTrigger.playground);
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => CodePlaygroundScreen(
          initialHtml: lang == 'html' ? widget.code : null,
          initialCss: lang == 'css' ? widget.code : null,
          initialJs:
              (lang == 'js' || lang == 'javascript') ? widget.code : null,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lang = widget.language.toLowerCase();
    final isWebLang = _webLanguages.contains(lang);

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: GlowColors.deepNight.withValues(alpha: 0.75),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: widget.accent.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(12, 4, 4, 4),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: GlowColors.border)),
            ),
            child: Row(
              children: [
                Text(
                  lang == 'plaintext' ? 'CODE' : lang.toUpperCase(),
                  style: GlowText.label(size: 10, color: widget.accent),
                ),
                const Spacer(),
                if (isWebLang)
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    icon: const Icon(Icons.play_circle_rounded, size: 18),
                    color: GlowColors.glow,
                    tooltip: 'Try it in Playground',
                    onPressed: () => _openPlayground(context),
                  ),
                IconButton(
                  visualDensity: VisualDensity.compact,
                  icon: Icon(
                    _copied ? Icons.check_rounded : Icons.copy_rounded,
                    size: 16,
                  ),
                  color: _copied ? GlowColors.glow : GlowColors.mistMuted,
                  tooltip: _copied ? 'Copied!' : 'Copy code',
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: widget.code));
                    HapticFeedback.selectionClick();
                    setState(() => _copied = true);
                    Future.delayed(const Duration(seconds: 2), () {
                      if (mounted) setState(() => _copied = false);
                    });
                  },
                ),
              ],
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: HighlightView(
              widget.code,
              language: widget.language,
              theme: _glowCodeTheme,
              padding: const EdgeInsets.all(12),
              textStyle: const TextStyle(
                fontFamily: 'monospace',
                fontSize: 13,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:url_launcher/url_launcher.dart';
import 'dart:convert';
import 'widgets/banner_ad_widget.dart';
import 'services/interstitial_ad_service.dart';
import 'services/rewarded_ad_service.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'models/quiz_question.dart';
import 'models/topic_manifest.dart';
import 'screens/paywall_screen.dart';
import 'screens/quiz_screen.dart' show QuizScreen, QuizResult;
import 'services/performance_service.dart';
import 'services/premium_access.dart';
import 'services/purchase_service.dart';
import 'services/app_share_service.dart';
import 'services/topics_manifest_repository.dart';
import 'theme/branch_style.dart';
import 'theme/glow_theme.dart';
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
  final XpGain? Function(String assetPath, {String? topicId}) onMarkAsRead;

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

  @override
  void initState() {
    super.initState();
    _loadTopicMetadata();
    _loadMarkdown();
    _checkQuizExists();
    purchaseService.isPro.addListener(_onProChanged);
    // Track navigation for interstitial ad (skipped when ads are off)
    interstitialAdService.handleWidgetPageNavigation();
    // Pre-load the quiz revive video (skipped for Pro)
    rewardedAdService.loadRewardedAd();
  }

  @override
  void dispose() {
    purchaseService.isPro.removeListener(_onProChanged);
    super.dispose();
  }

  void _onProChanged() {
    if (mounted) setState(() {});
  }

  String? get _topicId => widget.topicId ?? _topicMetadata?.id;

  /// This is a Pro lesson and the user does not have Pro.
  bool get _locked => premiumAccess.isTopicLocked(
    topicId: _topicId,
    assetPath: widget.assetPath,
  );

  /// Earlier lessons that must be finished before this one opens. Pro
  /// lessons show their Pro preview instead, so this is empty for them.
  List<String> get _missingPrerequisites =>
      _locked
          ? const []
          : premiumAccess.missingPrerequisites(
            topicId: _topicId,
            assetPath: widget.assetPath,
          );

  bool get _orderLocked => _missingPrerequisites.isNotEmpty;

  /// The lessons to finish first, in order, once their details are loaded.
  List<TopicMetadata> get _lessonsToFinish => [
    for (final id in _missingPrerequisites)
      ..._prerequisiteTopics.where((t) => t.id == id),
  ];

  Future<void> _unlock() async {
    await showPaywall(
      context,
      trigger: PaywallTrigger.lesson,
      lockedTitle: widget.title ?? _topicMetadata?.title,
    );
    if (mounted) setState(() {});
  }

  Future<void> _loadTopicMetadata() async {
    TopicMetadata? topic;
    if (widget.topicId != null) {
      topic = await topicsManifestRepository.findTopicById(widget.topicId!);
    } else {
      topic = await topicsManifestRepository.findTopicByLessonAsset(
        widget.assetPath,
      );
    }

    final prerequisiteTopics =
        topic == null
            ? const <TopicMetadata>[]
            : await topicsManifestRepository.findTopicsByIds(
              topic.prerequisites,
            );
    final relatedTopics =
        topic == null
            ? const <TopicMetadata>[]
            : await topicsManifestRepository.findTopicsByIds(
              topic.relatedTopicIds,
            );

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
      if (!mounted) return;
      setState(() => _markdownData = data);
    } catch (e) {
      if (!mounted) return;
      setState(() => _markdownData = 'Error loading ${widget.assetPath}');
    }
  }

  Future<void> _checkQuizExists() async {
    try {
      final quizPath = _resolvedQuizAssetPath;

      // Try to load the quiz file to check if it exists
      await rootBundle.loadString(quizPath);
      if (!mounted) return;
      setState(() => _hasQuiz = true);
    } catch (e) {
      // Quiz file doesn't exist
      if (!mounted) return;
      setState(() => _hasQuiz = false);
    }
  }

  bool _adShownAtStart = false;

  Future<void> _startQuiz() async {
    if (_locked) return _unlock();
    if (_orderLocked) return;
    // Check internet connection
    final connectivityResult = await Connectivity().checkConnectivity();
    if (connectivityResult.contains(ConnectivityResult.none)) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Please check your internet connection to attempt the quiz',
            ),
          ),
        );
      }
      return;
    }

    // Show interstitial ad before quiz starts
    // Use forceLoad: true to ensure ad is loaded if not already ready
    final adsOff = purchaseService.adsRemoved.value;
    if (!adsOff && !interstitialAdService.isAdReady && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Row(
            children: [
              SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: GlowColors.glow,
                ),
              ),
              SizedBox(width: 16),
              Text('Preparing quiz ...'),
            ],
          ),
          duration: Duration(seconds: 3),
        ),
      );
    }

    if (!adsOff) {
      _adShownAtStart = await interstitialAdService.showInterstitialAd(
        forceLoad: true,
      );
      // Small delay after ad dismissal to ensure smooth transition
      await Future.delayed(const Duration(milliseconds: 300));
    }

    if (!mounted) return;

    // Launch quiz
    _launchQuiz();
  }

  String get _resolvedQuizAssetPath {
    return widget.quizAssetPath ??
        _topicMetadata?.quizAsset ??
        '${widget.assetPath.replaceAll('.md', '')}_quiz.json';
  }

  Future<void> _launchQuiz() async {
    try {
      final quizPath = _resolvedQuizAssetPath;
      final quizData = await rootBundle.loadString(quizPath);

      // Parse JSON data
      final List<dynamic> jsonList = jsonDecode(quizData);
      final List<QuizQuestion> questions = QuizQuestion.fromJsonList(jsonList);

      if (questions.isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('No questions available in quiz file'),
              duration: Duration(seconds: 2),
            ),
          );
        }
        return;
      }

      // Navigate to quiz screen
      if (!mounted) return;

      final result = await Navigator.of(context).push<QuizResult>(
        MaterialPageRoute(
          builder:
              (context) => QuizScreen(
                questions: questions,
                timerDurationSeconds: 30,
                adShownAtStart: _adShownAtStart,
                accent: widget.accent,
                title: widget.title ?? _topicMetadata?.title,
              ),
        ),
      );

      // Optionally show result summary
      if (result != null && mounted) {
        // Save score
        await performanceService.saveQuizScore(
          widget.assetPath,
          result.correctAnswers,
          result.totalQuestions,
          topicId: widget.topicId ?? _topicMetadata?.id,
        );

        final gain = performanceService.awardQuizXp(result.score);
        if (!mounted) return;
        setState(() {});
        await celebrateXp(
          context,
          gain,
          reason: '${result.correctAnswers}/${result.totalQuestions} correct',
          color: widget.accent,
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading quiz: $e'),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    }
  }

  Future<void> _openTopic(TopicMetadata topic) async {
    await interstitialAdService.handleWidgetPageNavigation();
    if (!mounted) return;

    await Navigator.of(context).push(
      MaterialPageRoute(
        builder:
            (_) => WidgetPreviewPage(
              assetPath: topic.lessonAsset,
              quizAssetPath: topic.quizAsset,
              topicId: topic.id,
              title: topic.title,
              accent: widget.accent,
              onMarkAsRead: widget.onMarkAsRead,
            ),
      ),
    );
  }

  Future<void> _markRead() async {
    if (_locked) return _unlock();
    if (_orderLocked) return;
    final gain = widget.onMarkAsRead(
      widget.assetPath,
      topicId: widget.topicId ?? _topicMetadata?.id,
    );
    setState(() {});
    await celebrateXp(
      context,
      gain,
      reason: 'Lesson complete',
      color: widget.accent,
    );
  }

  Future<void> _openLink(String href) async {
    // A link to another lesson of the course opens it as that topic, so
    // its quiz, lock and progress work as from the home screen.
    final topic = await topicsManifestRepository.findTopicByLessonAsset(href);
    if (!mounted) return;
    if (topic != null) return _openTopic(topic);

    // Track navigation for interstitial ad
    await interstitialAdService.handleWidgetPageNavigation();
    if (!mounted) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder:
            (_) => WidgetPreviewPage(
              assetPath: href,
              quizAssetPath: null,
              topicId: null,
              title: null,
              accent: widget.accent,
              onMarkAsRead: widget.onMarkAsRead,
            ),
      ),
    );
  }

  Future<void> _openExternal(String href) async {
    final uri = Uri.tryParse(href);
    if (uri == null || !(uri.scheme == 'https' || uri.scheme == 'http')) {
      return;
    }
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      // No browser available; nothing else to do.
    }
  }

  @override
  Widget build(BuildContext context) {
    final accent = widget.accent;
    final effectiveTitle =
        widget.title ??
        _topicMetadata?.title ??
        widget.assetPath.split('/').last.replaceAll('.md', '');
    final isRead = performanceService.isRead(
      topicId: widget.topicId ?? _topicMetadata?.id,
      assetPath: widget.assetPath,
    );
    final locked = _locked;
    final orderLocked = _orderLocked;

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
      codeblockPadding: const EdgeInsets.all(14),
      codeblockDecoration: BoxDecoration(
        color: GlowColors.deepNight.withValues(alpha: 0.75),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: accent.withValues(alpha: 0.25)),
      ),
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
          children: [_buildActionBar(isRead), const BannerAdWidget()],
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
                          icon: Icons.ios_share_rounded,
                          tooltip: 'Share app',
                          onPressed: () {
                            appShareService.shareApp(
                              context,
                              extraText:
                                  'I am learning "$effectiveTitle" in the app.',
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
                          ? 'You have finished this lesson'
                          : locked
                          ? 'Pro lesson · free preview'
                          : orderLocked
                          ? 'Locked · finish the earlier lessons first'
                          : 'Read to the end and claim '
                              '+${PerformanceService.lessonXp} XP',
                      style: GlowText.caption(size: 14),
                    ),
                    const SizedBox(height: 18),
                    if (_topicMetadata != null) ...[
                      EntranceAnimation(index: 1, child: _buildTopicOverview()),
                      const SizedBox(height: 16),
                    ],
                  ]),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(18, 0, 18, 28),
                sliver: SliverToBoxAdapter(
                  child:
                      _markdownData == null
                          ? Padding(
                            padding: const EdgeInsets.all(40),
                            child: Center(
                              child: CircularProgressIndicator(color: accent),
                            ),
                          )
                          : orderLocked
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
                                  padding: const EdgeInsets.fromLTRB(
                                    18,
                                    14,
                                    18,
                                    20,
                                  ),
                                  child: MarkdownBody(
                                    data:
                                        locked
                                            ? lessonPreview(_markdownData!)
                                            : _markdownData!,
                                    styleSheet: styleSheet,
                                    selectable: false,
                                    onTapLink: (text, href, title) {
                                      if (href != null &&
                                          href.startsWith('assets/') &&
                                          href.endsWith('.md')) {
                                        _openLink(href);
                                      } else if (href != null) {
                                        _openExternal(href);
                                      }
                                    },
                                  ),
                                ),
                                if (locked) ...[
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
    Widget bar(Widget child) => Container(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 10),
      decoration: BoxDecoration(
        color: GlowColors.deepNight.withValues(alpha: 0.95),
        border: const Border(top: BorderSide(color: GlowColors.border)),
      ),
      child: child,
    );
    if (!isRead && _orderLocked) {
      final lessons = _lessonsToFinish;
      return bar(
        GlowButton(
          label:
              lessons.isEmpty
                  ? 'Finish earlier lessons'
                  : 'Start: ${lessons.first.title}',
          icon: Icons.arrow_forward_rounded,
          color: accent,
          onPressed: lessons.isEmpty ? null : () => _openTopic(lessons.first),
        ),
      );
    }
    if (_locked) {
      return bar(
        GlowButton(
          label: 'Unlock with Pro',
          icon: Icons.workspace_premium_rounded,
          color: GlowColors.gold,
          onPressed: _unlock,
        ),
      );
    }
    final markButton =
        isRead
            ? const GhostButton(
              label: 'Completed',
              icon: Icons.verified_rounded,
              color: GlowColors.glow,
            )
            : _hasQuiz
            ? GhostButton(
              label: 'Claim +${PerformanceService.lessonXp} XP',
              icon: Icons.bolt_rounded,
              color: GlowColors.gold,
              onPressed: _markRead,
            )
            : GlowButton(
              label: 'Claim +${PerformanceService.lessonXp} XP',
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
              children:
                  _prerequisiteTopics.map((prerequisite) {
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
              children:
                  _relatedTopics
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
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GlowText.caption(size: 13, color: GlowColors.mist),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

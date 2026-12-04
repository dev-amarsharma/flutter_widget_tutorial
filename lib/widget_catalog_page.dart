import 'dart:async';
import 'dart:convert';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'models/catalog_section.dart';
import 'models/quiz_question.dart';
import 'screens/course_map_screen.dart';
import 'screens/paywall_screen.dart';
import 'screens/quiz_screen.dart' show QuizScreen, QuizResult;
import 'services/app_config_service.dart';
import 'services/catalog_service.dart';
import 'services/daily_challenge_service.dart';
import 'services/lesson_of_day_service.dart';
import 'services/performance_service.dart';
import 'services/premium_access.dart';
import 'services/purchase_service.dart';
import 'services/rewarded_ad_service.dart';
import 'theme/branch_style.dart';
import 'theme/glow_theme.dart';
import 'widgets/glow_widgets.dart';
import 'widgets/native_ad_widget.dart';
import 'widgets/pro_widgets.dart';
import 'widgets/rewards.dart';

class WidgetCatalogPage extends StatefulWidget {
  /// Opens a lesson. [accent] is the base colour of the lesson's branch.
  final Future<void> Function(CatalogItem item, Color accent) onOpenWidget;
  final VoidCallback onClear;
  final VoidCallback onOpenSettings;
  final VoidCallback onOpenPerformance;

  const WidgetCatalogPage({
    super.key,
    required this.onOpenWidget,
    required this.onClear,
    required this.onOpenSettings,
    required this.onOpenPerformance,
  });

  @override
  State<WidgetCatalogPage> createState() => _WidgetCatalogPageState();
}

class _WidgetCatalogPageState extends State<WidgetCatalogPage> {
  late ScrollController _scrollController;
  late TextEditingController _searchController;
  List<CatalogSection> _catalogSections = const [];
  bool _isLoadingCatalog = true;
  String? _catalogLoadError;
  Timer? _saveTimer;
  String _searchQuery = '';
  bool _showBookmarksOnly = false;
  CatalogItem? _lessonOfDay;
  bool _dailyChallengeCompleted = false;
  final Set<String> _expanded = {};
  static const _prefsScrollKey = 'catalog_scroll_offset';

  /// Bonus XP for each correct answer in a branch challenge.
  static const _branchChallengeXpPerAnswer = 2;

  /// Load all quiz questions from widgets in a category
  Future<List<QuizQuestion>> _loadCategoryQuizQuestions(
    List<CatalogItem> items,
  ) async {
    final List<QuizQuestion> allQuestions = [];

    for (final item in items) {
      final quizPath = item.quizAssetPath;

      try {
        final quizData = await rootBundle.loadString(quizPath);
        final List<dynamic> jsonList = jsonDecode(quizData);
        final questions = QuizQuestion.fromJsonList(jsonList);
        allQuestions.addAll(questions);
      } catch (e) {
        // Quiz file doesn't exist for this widget, skip it
        debugPrint('Quiz file not found: $quizPath');
      }
    }

    return allQuestions;
  }

  /// Check internet connectivity
  Future<bool> _checkConnectivity() async {
    try {
      final result = await Connectivity().checkConnectivity();
      return !result.contains(ConnectivityResult.none);
    } catch (e) {
      debugPrint('Error checking connectivity: $e');
      return false;
    }
  }

  void _toast(String message, {IconData? icon, Color color = GlowColors.pink}) {
    showGlowToast(
      context,
      message: message,
      icon: icon ?? Icons.info_outline_rounded,
      color: color,
    );
  }

  void _showLoading(String title, String message) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => glowLoadingDialog(title, message),
    );
  }

  /// Whether the user may see this lesson's content (and its quiz
  /// questions): everything except Pro lessons they have not unlocked.
  bool _isUnlockedContent(CatalogItem item) => !premiumAccess.isTopicLocked(
        topicId: item.topicId,
        assetPath: item.assetPath,
      );

  /// Start quiz for a category
  Future<void> _startCategoryQuiz(CatalogSection section) async {
    final items = section.items.where(_isUnlockedContent).toList();
    final categoryName = section.title;
    final accent = BranchStyle.of(section).color;

    if (items.isEmpty) {
      // A Pro branch with nothing free to quiz on.
      await showPaywall(context);
      if (mounted) setState(() {});
      return;
    }

    if (!mounted) return;
    final hasInternet = await _checkConnectivity();

    if (!hasInternet) {
      if (!mounted) return;
      _toast(
        'No internet connection. Please check your connection and try again.',
        icon: Icons.wifi_off_rounded,
      );
      return;
    }

    if (!mounted) return;
    _showLoading('Loading quiz', 'Please wait while we prepare your questions...');

    try {
      String? adError;

      await rewardedAdService.loadRewardedAd(
        onAdFailed: (error) {
          adError = error;
        },
      );

      // Wait a bit for ad to load (Pro users get no ads).
      if (!purchaseService.isPro.value) {
        await Future.delayed(const Duration(seconds: 2));
      }

      final questions = await _loadCategoryQuizQuestions(items);

      if (!mounted) return;
      Navigator.of(context).pop(); // Close loading dialog

      if (questions.isEmpty) {
        _toast(
          'No quiz questions available for $categoryName',
          color: GlowColors.orange,
        );
        return;
      }

      if (adError != null) {
        _toast(
          'Content loading failed. Please try after some time.',
          color: GlowColors.orange,
        );
      }

      final before = XpSnapshot();
      final result = await Navigator.of(context).push<QuizResult>(
        MaterialPageRoute(
          builder: (context) => QuizScreen(
            questions: questions,
            timerDurationSeconds: 30,
            quizTitle: categoryName,
            accent: accent,
          ),
        ),
      );

      if (result != null && mounted) {
        final bonus = result.correctAnswers * _branchChallengeXpPerAnswer;
        if (bonus > 0) await performanceService.addBonusXp(bonus);
        if (!mounted) return;
        await celebrateProgress(
          context,
          before,
          reason:
              '${result.correctAnswers}/${result.totalQuestions} correct',
          color: accent,
        );
        if (mounted) setState(() {});
      }
    } catch (e) {
      if (!mounted) return;
      Navigator.of(context).pop(); // Close loading dialog
      _toast('Error loading quiz: $e');
    }
  }

  Future<void> _startDailyChallenge() async {
    if (_dailyChallengeCompleted) {
      _toast(
        'Daily challenge done. Come back tomorrow!',
        icon: Icons.check_circle_rounded,
        color: GlowColors.glow,
      );
      return;
    }

    if (!mounted) return;
    _showLoading('Loading challenge', 'Preparing your daily questions...');

    try {
      await rewardedAdService.loadRewardedAd(onAdFailed: (_) {});
      if (!purchaseService.isPro.value) {
        await Future.delayed(const Duration(seconds: 1));
      }

      final questions = await dailyChallengeService.loadQuestions(
        _catalogSections,
        include: _isUnlockedContent,
      );

      if (!mounted) return;
      Navigator.of(context).pop();

      if (questions.isEmpty) {
        _toast(
          'No challenge questions available today.',
          color: GlowColors.orange,
        );
        return;
      }

      final before = XpSnapshot();
      final result = await Navigator.of(context).push<QuizResult>(
        MaterialPageRoute(
          builder: (context) => QuizScreen(
            questions: questions,
            timerDurationSeconds: dailyChallengeTimerSeconds,
            quizTitle: 'Daily Challenge',
            accent: GlowColors.gold,
          ),
        ),
      );

      if (result != null && mounted) {
        final bonusXp = await dailyChallengeService.markCompleted();
        await performanceService.addBonusXp(bonusXp);
        if (!mounted) return;
        setState(() => _dailyChallengeCompleted = true);
        await celebrateProgress(
          context,
          before,
          reason: 'Daily challenge done!',
          color: GlowColors.gold,
          dailyChallengeCompleted: true,
        );
        if (mounted) setState(() {});
      }
    } catch (e) {
      if (!mounted) return;
      Navigator.of(context).pop();
      _toast('Error loading daily challenge: $e');
    }
  }

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _searchController = TextEditingController();
    _scrollController.addListener(_onScroll);
    _loadCatalogSections();
    _loadScrollOffset();
  }

  Future<void> _loadCatalogSections() async {
    try {
      final sections = await catalogService.loadCatalogSections();
      if (!mounted) return;
      final lotd = await lessonOfDayService.getLessonOfDay(
        sections,
        isRead: performanceService.isRead,
        // Only lessons the user can open now: free (or Pro owned) and with
        // the earlier lessons done.
        isAvailable: (item) => premiumAccess.isOpen(
          topicId: item.topicId,
          assetPath: item.assetPath,
        ),
      );
      if (!mounted) return;
      setState(() {
        _catalogSections = sections;
        _lessonOfDay = lotd;
        _dailyChallengeCompleted = dailyChallengeService.isCompletedToday;
        _isLoadingCatalog = false;
        // Open the first branch that still has lessons to do.
        for (final s in sections) {
          if (_readCount(s) < s.items.length) {
            _expanded.add(s.title);
            break;
          }
        }
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _catalogLoadError = '$e';
        _isLoadingCatalog = false;
      });
    }
  }

  void _onScroll() {
    _saveTimer?.cancel();
    _saveTimer = Timer(const Duration(milliseconds: 400), _saveScrollOffset);
  }

  Future<void> _loadScrollOffset() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final double? offset = prefs.getDouble(_prefsScrollKey);
      if (offset != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (_scrollController.hasClients) {
            final max = _scrollController.position.maxScrollExtent;
            _scrollController.jumpTo(offset.clamp(0.0, max));
          }
        });
      }
    } catch (e) {
      debugPrint('Error loading scroll offset: $e');
    }
  }

  Future<void> _saveScrollOffset() async {
    if (!_scrollController.hasClients) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setDouble(_prefsScrollKey, _scrollController.offset);
    } catch (e) {
      debugPrint('Error saving scroll offset: $e');
    }
  }

  @override
  void dispose() {
    _saveTimer?.cancel();
    _saveScrollOffset();
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  bool _isRead(CatalogItem item) => performanceService.isRead(
        topicId: item.topicId,
        assetPath: item.assetPath,
      );

  bool _isBookmarked(CatalogItem item) => performanceService.isBookmarked(
        topicId: item.topicId,
        assetPath: item.assetPath,
      );

  bool _prerequisitesMet(CatalogItem item) => item.prerequisites.every(
        (topicId) => performanceService.isRead(topicId: topicId, assetPath: ''),
      );

  int _readCount(CatalogSection section) =>
      section.items.where(_isRead).length;

  bool _matchesFilters(CatalogItem item) {
    if (_showBookmarksOnly && !_isBookmarked(item)) return false;
    final query = _searchQuery.trim().toLowerCase();
    return query.isEmpty ||
        item.name.toLowerCase().contains(query) ||
        item.category.toLowerCase().contains(query) ||
        item.type.toLowerCase().contains(query) ||
        item.level.toLowerCase().contains(query) ||
        (item.description?.toLowerCase().contains(query) ?? false);
  }

  List<CatalogSection> get _filteredSections => _catalogSections
      .map((s) => s.copyWithItems(s.items.where(_matchesFilters).toList()))
      .where((s) => s.items.isNotEmpty)
      .toList();

  Map<String, CatalogSection> get _sectionByItemKey {
    final map = <String, CatalogSection>{};
    for (final s in _catalogSections) {
      for (final item in s.items) {
        map.putIfAbsent(item.topicId ?? item.assetPath, () => s);
      }
    }
    return map;
  }

  BranchStyle _styleFor(CatalogItem item, Map<String, CatalogSection> byKey) {
    final section = byKey[item.topicId ?? item.assetPath];
    return section == null
        ? const BranchStyle(GlowColors.glow, Icons.explore_rounded)
        : BranchStyle.of(section);
  }

  List<CatalogItem> get _continueLearningItems {
    final seenIds = <String>{};
    final items = <CatalogItem>[];

    for (final section in _catalogSections) {
      for (final item in section.items) {
        final key = item.topicId ?? item.assetPath;
        if (!seenIds.add(key) || item.isLegacy) continue;
        if (!_isRead(item) &&
            _prerequisitesMet(item) &&
            _isUnlockedContent(item) &&
            _matchesFilters(item)) {
          items.add(item);
        }
      }
    }

    return items.take(6).toList();
  }

  Future<void> _toggleBookmark(CatalogItem item) async {
    HapticFeedback.selectionClick();
    final wasBookmarked = _isBookmarked(item);
    await performanceService.toggleBookmark(
      item.assetPath,
      topicId: item.topicId,
    );
    if (!mounted) return;
    setState(() {});
    _toast(
      wasBookmarked ? 'Removed from saved' : 'Saved for later',
      icon: wasBookmarked
          ? Icons.favorite_border_rounded
          : Icons.favorite_rounded,
      color: GlowColors.pink,
    );
  }

  @override
  Widget build(BuildContext context) {
    final filteredSections = _filteredSections;
    final continueLearning = _continueLearningItems;
    final byKey = _sectionByItemKey;
    final isFiltering = _searchQuery.trim().isNotEmpty || _showBookmarksOnly;
    final config = appConfigService.config;

    return SafeArea(
      bottom: false,
      child: CustomScrollView(
        controller: _scrollController,
        physics: const BouncingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics(),
        ),
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 0),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                _buildTopBar(),
                const SizedBox(height: 22),
                EntranceAnimation(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(config.catalogTitle, style: GlowText.display()),
                      const SizedBox(height: 4),
                      Text(
                        config.description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: GlowText.caption(size: 14),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                EntranceAnimation(index: 1, child: _buildPlayerCard()),
                const SizedBox(height: 22),
                if (!_isLoadingCatalog && _catalogLoadError == null) ...[
                  const SectionLabel('Today'),
                  EntranceAnimation(index: 2, child: _buildTodayRow(byKey)),
                  const SizedBox(height: 12),
                  EntranceAnimation(index: 3, child: _buildCourseMapCard()),
                  if (premiumAccess.enabled &&
                      !purchaseService.isPro.value) ...[
                    const SizedBox(height: 12),
                    EntranceAnimation(
                      index: 3,
                      child: GoProCard(
                        onTap: () async {
                          await showPaywall(context);
                          if (mounted) setState(() {});
                        },
                      ),
                    ),
                  ],
                  const SizedBox(height: 22),
                ],
                EntranceAnimation(index: 4, child: _buildSearchRow()),
                const SizedBox(height: 22),
              ]),
            ),
          ),
          if (continueLearning.isNotEmpty) ...[
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              sliver: SliverToBoxAdapter(
                child: SectionLabel(
                  'Up next',
                  trailing: Text(
                    '+${PerformanceService.xpPerLesson} XP each',
                    style: GlowText.caption(size: 12, color: GlowColors.gold),
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 172,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  itemCount: continueLearning.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 12),
                  itemBuilder: (context, index) {
                    final item = continueLearning[index];
                    return EntranceAnimation(
                      index: index,
                      child: _buildUpNextCard(
                        item,
                        _styleFor(item, byKey),
                        isFirst: index == 0,
                      ),
                    );
                  },
                ),
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 26)),
          ],
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            sliver: SliverToBoxAdapter(
              child: SectionLabel(
                _showBookmarksOnly ? 'Saved lessons' : 'Learning paths',
                trailing: Text(
                  '${filteredSections.length} branches',
                  style: GlowText.caption(size: 12),
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(18, 0, 18, 32),
            sliver: _isLoadingCatalog
                ? const SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.all(32),
                      child: Center(child: CircularProgressIndicator()),
                    ),
                  )
                : _catalogLoadError != null
                    ? SliverToBoxAdapter(
                        child: GlassCard(
                          child: Text(
                            'Failed to load catalog: $_catalogLoadError',
                            textAlign: TextAlign.center,
                            style: GlowText.body(size: 14),
                          ),
                        ),
                      )
                    : filteredSections.isEmpty
                        ? SliverToBoxAdapter(child: _buildEmptyState())
                        : _buildCatalogSliver(
                            filteredSections,
                            forceExpanded: isFiltering,
                          ),
          ),
        ],
      ),
    );
  }

  /// Branch cards with a native ad after every 3 branches.
  Widget _buildCatalogSliver(
    List<CatalogSection> sections, {
    required bool forceExpanded,
  }) {
    final entries = <CatalogSection?>[];
    for (int i = 0; i < sections.length; i++) {
      entries.add(sections[i]);
      if ((i + 1) % 3 == 0 && i + 1 < sections.length) entries.add(null);
    }

    return SliverList(
      delegate: SliverChildBuilderDelegate(
        (context, index) {
          final section = entries[index];
          if (section == null) {
            return const Padding(
              padding: EdgeInsets.only(bottom: 16),
              child: NativeAdWidget(),
            );
          }
          return Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: EntranceAnimation(
              index: index,
              child: _buildBranchCard(
                section,
                expanded: forceExpanded || _expanded.contains(section.title),
              ),
            ),
          );
        },
        childCount: entries.length,
      ),
    );
  }

  Widget _buildTopBar() {
    final streak = performanceService.streakCount;
    return Row(
      children: [
        const IconTile(
          icon: Icons.school_rounded,
          color: GlowColors.glow,
          filled: true,
        ),
        const Spacer(),
        StatChip(
          icon: Icons.local_fire_department_rounded,
          value: '$streak',
          color: streak > 0 ? GlowColors.orange : GlowColors.mistFaint,
          tooltip: 'Daily streak',
        ),
        const SizedBox(width: 8),
        StatChip(
          icon: Icons.bolt_rounded,
          value: '${performanceService.totalXp}',
          color: GlowColors.gold,
          tooltip: 'Total XP',
        ),
        const SizedBox(width: 8),
        GlowIconButton(
          icon: Icons.hub_rounded,
          tooltip: 'Course mind map',
          onPressed: _openCourseMap,
        ),
        const SizedBox(width: 8),
        GlowIconButton(
          icon: Icons.settings_rounded,
          tooltip: 'Settings',
          onPressed: widget.onOpenSettings,
        ),
      ],
    );
  }

  Future<void> _openCourseMap() async {
    if (_catalogSections.isEmpty) return;
    HapticFeedback.selectionClick();
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => CourseMapScreen(
          sections: _catalogSections,
          onOpenLesson: widget.onOpenWidget,
        ),
      ),
    );
    if (mounted) setState(() {});
  }

  Widget _buildCourseMapCard() {
    return GlassCard(
      accent: GlowColors.violet,
      padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
      onTap: _openCourseMap,
      child: Row(
        children: [
          const IconTile(
            icon: Icons.hub_rounded,
            color: GlowColors.violet,
            filled: true,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Course mind map', style: GlowText.title(size: 17)),
                const SizedBox(height: 2),
                Text(
                  'See how every branch connects and follow the route.',
                  style: GlowText.caption(size: 12.5),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded, color: GlowColors.mistMuted),
        ],
      ),
    );
  }

  Widget _buildPlayerCard() {
    final p = performanceService;
    final total =
        _catalogSections.fold<int>(0, (sum, s) => sum + s.items.length);
    final read = _catalogSections.fold<int>(0, (sum, s) => sum + _readCount(s));
    final maxLevel = p.level >= xpThresholds.length - 1;

    return GlassCard(
      accent: GlowColors.glow,
      glowing: true,
      onTap: widget.onOpenPerformance,
      child: Row(
        children: [
          GlowRing(
            value: maxLevel ? 1 : p.levelProgress,
            size: 68,
            stroke: 6,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'LV',
                  style: GlowText.label(size: 9, color: GlowColors.mistMuted),
                ),
                Text('${p.level + 1}', style: GlowText.number(size: 22)),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(p.levelName, style: GlowText.title(size: 20)),
                const SizedBox(height: 2),
                Text(
                  maxLevel
                      ? 'Max level reached!'
                      : '${p.xpToNextLevel} XP to next level',
                  style: GlowText.caption(),
                ),
                const SizedBox(height: 8),
                GlowProgressBar(value: maxLevel ? 1 : p.levelProgress, height: 6),
                const SizedBox(height: 8),
                Row(
                  children: [
                    GlowPill(
                      text: '$read/$total lessons',
                      icon: Icons.menu_book_rounded,
                      color: GlowColors.cyan,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          const Icon(Icons.chevron_right_rounded, color: GlowColors.mistMuted),
        ],
      ),
    );
  }

  Widget _buildTodayRow(Map<String, CatalogSection> byKey) {
    final lesson = _lessonOfDay;
    final lessonRead = lesson != null && _isRead(lesson);
    final lessonStyle =
        lesson == null ? null : _styleFor(lesson, byKey);
    final done = _dailyChallengeCompleted;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: _TodayTile(
              color: GlowColors.violet,
              icon: lessonRead
                  ? Icons.check_rounded
                  : Icons.auto_stories_rounded,
              label: 'LESSON OF THE DAY',
              title: lesson?.name ?? 'All caught up!',
              footer: lesson == null
                  ? 'Every lesson read'
                  : lessonRead
                      ? 'Done · read again'
                      : '+${PerformanceService.xpPerLesson} XP',
              done: lessonRead,
              onTap: lesson == null
                  ? null
                  : () => widget.onOpenWidget(lesson, lessonStyle!.color),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _TodayTile(
              color: GlowColors.gold,
              icon: done ? Icons.check_rounded : Icons.bolt_rounded,
              label: 'DAILY CHALLENGE',
              title: done ? 'Completed!' : '$dailyChallengeQuestionCount quick questions',
              footer: done
                  ? 'Back tomorrow'
                  : '+$dailyChallengeBonusXp XP bonus',
              done: done,
              onTap: _startDailyChallenge,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchRow() {
    final saved = performanceService.bookmarks.length;
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: _searchController,
            onChanged: (value) => setState(() => _searchQuery = value),
            style: GlowText.body(size: 15),
            decoration: InputDecoration(
              hintText: 'Search topics, levels or types',
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: _searchQuery.isEmpty
                  ? null
                  : IconButton(
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _searchQuery = '');
                      },
                      icon: const Icon(Icons.close_rounded),
                    ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Pressable(
          onTap: () {
            HapticFeedback.selectionClick();
            setState(() => _showBookmarksOnly = !_showBookmarksOnly);
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            height: 54,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: _showBookmarksOnly
                  ? GlowColors.pink.withValues(alpha: 0.18)
                  : GlowColors.moss,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: _showBookmarksOnly
                    ? GlowColors.pink
                    : GlowColors.border,
              ),
              boxShadow: _showBookmarksOnly
                  ? [
                      BoxShadow(
                        color: GlowColors.pink.withValues(alpha: 0.3),
                        blurRadius: 14,
                      ),
                    ]
                  : null,
            ),
            child: Row(
              children: [
                Icon(
                  _showBookmarksOnly
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  color: GlowColors.pink,
                  size: 20,
                ),
                const SizedBox(width: 6),
                Text('$saved', style: GlowText.number(size: 15)),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    final bookmarks = _showBookmarksOnly;
    return GlassCard(
      child: Column(
        children: [
          IconTile(
            icon: bookmarks
                ? Icons.favorite_border_rounded
                : Icons.search_off_rounded,
            color: bookmarks ? GlowColors.pink : GlowColors.violet,
            size: 56,
          ),
          const SizedBox(height: 12),
          Text(
            bookmarks ? 'No saved lessons yet' : 'Nothing glows here',
            style: GlowText.title(size: 18),
          ),
          const SizedBox(height: 4),
          Text(
            bookmarks
                ? 'Tap the heart on any lesson to save it for later.'
                : 'No topics match your search. Try another word.',
            textAlign: TextAlign.center,
            style: GlowText.caption(),
          ),
        ],
      ),
    );
  }

  Widget _buildUpNextCard(
    CatalogItem item,
    BranchStyle style, {
    required bool isFirst,
  }) {
    return SizedBox(
      width: 228,
      child: GlassCard(
        accent: style.color,
        glowing: isFirst,
        padding: const EdgeInsets.all(16),
        onTap: () => widget.onOpenWidget(item, style.color),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                IconTile(icon: style.icon, color: style.color, size: 36),
                const Spacer(),
                GlowPill(text: item.level, color: levelColor(item.level)),
              ],
            ),
            const SizedBox(height: 12),
            Expanded(
              child: Text(
                item.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: GlowText.title(size: 18),
              ),
            ),
            Row(
              children: [
                const Icon(Icons.bolt_rounded, size: 16, color: GlowColors.gold),
                const SizedBox(width: 2),
                Text(
                  '+${PerformanceService.xpPerLesson} XP',
                  style: GlowText.caption(size: 12, color: GlowColors.gold),
                ),
                if (item.estimatedMinutes != null) ...[
                  const SizedBox(width: 10),
                  const Icon(
                    Icons.schedule_rounded,
                    size: 14,
                    color: GlowColors.mistMuted,
                  ),
                  const SizedBox(width: 3),
                  Text(
                    '${item.estimatedMinutes} min',
                    style: GlowText.caption(size: 12),
                  ),
                ],
                const Spacer(),
                Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: style.color,
                    boxShadow: [
                      BoxShadow(
                        color: style.color.withValues(alpha: 0.5),
                        blurRadius: 10,
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.play_arrow_rounded,
                    size: 20,
                    color: GlowColors.deepNight,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBranchCard(CatalogSection section, {required bool expanded}) {
    final style = BranchStyle.of(section);
    final color = style.color;
    final readCount = _readCount(section);
    final total = section.items.length;
    final progress = total == 0 ? 0.0 : readCount / total;
    final complete = total > 0 && readCount == total;
    final xpLeft = (total - readCount) * PerformanceService.xpPerLesson;

    return GlassCard(
      accent: color,
      glowing: complete || expanded,
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Pressable(
            pressedScale: 0.99,
            onTap: () => setState(() {
              if (!_expanded.remove(section.title)) {
                _expanded.add(section.title);
              }
            }),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      IconTile(
                        icon: complete ? Icons.emoji_events_rounded : style.icon,
                        color: color,
                        size: 50,
                        filled: complete,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(section.title, style: GlowText.title(size: 19)),
                            if (section.description != null &&
                                section.description!.isNotEmpty)
                              Padding(
                                padding: const EdgeInsets.only(top: 2),
                                child: Text(
                                  section.description!,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: GlowText.caption(size: 12),
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      GlowRing(
                        value: progress,
                        color: color,
                        size: 50,
                        stroke: 4,
                        child: Text(
                          '${(progress * 100).round()}%',
                          style: GlowText.number(size: 12),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      if (section.level != null) ...[
                        GlowPill(
                          text: section.level!,
                          color: levelColor(section.level!),
                        ),
                        const SizedBox(width: 8),
                      ],
                      GlowPill(
                        text: '$readCount/$total',
                        color: color,
                        icon: Icons.menu_book_rounded,
                      ),
                      const SizedBox(width: 8),
                      if (!complete)
                        Flexible(
                          child: Text(
                            '+$xpLeft XP',
                            overflow: TextOverflow.ellipsis,
                            style: GlowText.caption(
                              size: 12,
                              color: GlowColors.gold,
                            ),
                          ),
                        )
                      else
                        const GlowPill(
                          text: 'Mastered',
                          color: GlowColors.gold,
                          icon: Icons.star_rounded,
                        ),
                      const Spacer(),
                      AnimatedRotation(
                        turns: expanded ? 0.5 : 0,
                        duration: const Duration(milliseconds: 250),
                        child: const Icon(
                          Icons.keyboard_arrow_down_rounded,
                          color: GlowColors.mistMuted,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 320),
            curve: Curves.easeOutCubic,
            alignment: Alignment.topCenter,
            child: !expanded
                ? const SizedBox(width: double.infinity)
                : Padding(
                    padding: const EdgeInsets.fromLTRB(12, 0, 12, 14),
                    child: Column(
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            color: GlowColors.deepNight.withValues(alpha: 0.35),
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: GlowColors.border),
                          ),
                          child: Column(
                            children: [
                              for (var i = 0; i < section.items.length; i++) ...[
                                if (i > 0)
                                  const Divider(
                                    height: 1,
                                    indent: 64,
                                    endIndent: 12,
                                  ),
                                _buildLessonRow(section.items[i], i, color),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                        GlowButton(
                          label: 'Branch challenge',
                          icon: Icons.sports_esports_rounded,
                          color: color,
                          onPressed: () => _startCategoryQuiz(section),
                        ),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildLessonRow(CatalogItem item, int index, Color color) {
    final isRead = _isRead(item);
    final bookmarked = _isBookmarked(item);
    final proLocked = premiumAccess.isTopicLocked(
      topicId: item.topicId,
      assetPath: item.assetPath,
    );
    final locked = !isRead && !proLocked && !_prerequisitesMet(item);
    final score = performanceService.getQuizScore(
      topicId: item.topicId,
      assetPath: item.assetPath,
    );
    final meta = [
      if (!item.isLegacy) item.level,
      item.type,
      if (item.estimatedMinutes != null) '${item.estimatedMinutes} min',
      if (score != null) 'Quiz $score%',
    ].join(' · ');

    return Pressable(
      pressedScale: 0.98,
      onTap: () => widget.onOpenWidget(item, color),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 11, 6, 11),
        child: Row(
          children: [
            IconTile(
              text: isRead || locked || proLocked ? null : '${index + 1}',
              icon: isRead
                  ? Icons.check_rounded
                  : proLocked
                      ? Icons.workspace_premium_rounded
                      : locked
                          ? Icons.lock_rounded
                          : null,
              color: proLocked
                  ? GlowColors.gold
                  : locked
                      ? GlowColors.mistFaint
                      : color,
              size: 40,
              filled: isRead,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.name,
                    style: GlowText.body(
                      size: 15,
                      weight: FontWeight.w700,
                      color: locked ? GlowColors.mistMuted : GlowColors.mist,
                    ),
                  ),
                  Text(
                    proLocked
                        ? 'Pro lesson · free preview'
                        : locked
                            ? 'Locked · finish earlier lessons'
                            : meta,
                    style: GlowText.caption(size: 12),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            if (isRead)
              Icon(Icons.verified_rounded, color: color, size: 22)
            else if (proLocked)
              const ProBadge()
            else
              GlowPill(
                text: '+${PerformanceService.xpPerLesson}',
                icon: Icons.bolt_rounded,
                color: locked ? GlowColors.mistFaint : GlowColors.gold,
              ),
            IconButton(
              visualDensity: VisualDensity.compact,
              tooltip: bookmarked ? 'Remove from saved' : 'Save for later',
              onPressed: () => _toggleBookmark(item),
              icon: AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                transitionBuilder: (child, anim) =>
                    ScaleTransition(scale: anim, child: child),
                child: Icon(
                  bookmarked
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  key: ValueKey(bookmarked),
                  color: bookmarked ? GlowColors.pink : GlowColors.mistFaint,
                  size: 20,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// One of the two "Today" tiles (lesson of the day, daily challenge).
class _TodayTile extends StatelessWidget {
  final Color color;
  final IconData icon;
  final String label;
  final String title;
  final String footer;
  final bool done;
  final VoidCallback? onTap;

  const _TodayTile({
    required this.color,
    required this.icon,
    required this.label,
    required this.title,
    required this.footer,
    required this.done,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      accent: color,
      glowing: !done,
      padding: const EdgeInsets.all(14),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconTile(icon: icon, color: color, size: 38, filled: done),
          const SizedBox(height: 10),
          Text(label, style: GlowText.label(size: 10, color: color)),
          const SizedBox(height: 2),
          Text(
            title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: GlowText.title(size: 16),
          ),
          const Spacer(),
          const SizedBox(height: 8),
          Text(
            footer,
            style: GlowText.caption(
              size: 12,
              color: done ? GlowColors.mistMuted : GlowColors.gold,
            ),
          ),
        ],
      ),
    );
  }
}

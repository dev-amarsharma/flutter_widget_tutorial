import 'package:flutter/material.dart';
import 'dart:async';
import 'package:flutter/services.dart';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'models/catalog_section.dart';
import 'models/quiz_question.dart';
import 'screens/course_map_screen.dart';
import 'screens/paywall_screen.dart';
import 'screens/quiz_screen.dart' show QuizScreen, QuizResult;
import 'screens/settings_screen.dart';
import 'services/catalog_service.dart';
import 'services/app_share_service.dart';
import 'services/performance_service.dart';
import 'services/premium_access.dart';
import 'services/purchase_service.dart';
import 'services/rewarded_ad_service.dart';
import 'theme/branch_style.dart';
import 'theme/glow_theme.dart';
import 'widgets/custom_dialog.dart';
import 'widgets/glow_widgets.dart';
import 'widgets/pro_widgets.dart';
import 'widgets/rewards.dart';

class WidgetCatalogPage extends StatefulWidget {
  /// Opens a lesson. [accent] is the base colour of the lesson's branch.
  final Future<void> Function(CatalogItem item, Color accent) onOpenWidget;
  final VoidCallback onClear;
  final VoidCallback onOpenPerformance;

  const WidgetCatalogPage({
    super.key,
    required this.onOpenWidget,
    required this.onClear,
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
  final Set<String> _expanded = {};
  bool _expandedInitialised = false;
  static const _prefsScrollKey = 'catalog_scroll_offset';

  /// Load all quiz questions from widgets in a category
  Future<List<QuizQuestion>> _loadCategoryQuizQuestions(
    List<CatalogItem> items,
  ) async {
    final List<QuizQuestion> allQuestions = [];

    for (final item in items) {
      final quizPath = item.quizAssetPath;

      try {
        // Try to load the quiz file
        final quizData = await rootBundle.loadString(quizPath);
        final List<dynamic> jsonList = jsonDecode(quizData);
        final questions = QuizQuestion.fromJsonList(jsonList);
        allQuestions.addAll(questions);
      } catch (e) {
        // Quiz file doesn't exist for this widget, skip it
        // ignore: avoid_print
        print('Quiz file not found: $quizPath');
      }
    }

    return allQuestions;
  }

  /// Check internet connectivity
  Future<bool> _checkConnectivity() async {
    try {
      final connectivityResult = await Connectivity().checkConnectivity();
      return !connectivityResult.contains(ConnectivityResult.none);
    } catch (e) {
      // ignore: avoid_print
      print('Error checking connectivity: $e');
      return false;
    }
  }

  /// Start quiz for a category
  Future<void> _startCategoryQuiz(CatalogSection section) async {
    // Only lessons the user can open right now: not behind Pro and with
    // the earlier lessons finished.
    final items = section.items.where(_canOpen).toList();
    final categoryName = section.title;

    if (items.isEmpty) {
      if (section.items.any(_isProLocked)) {
        await showPaywall(context, trigger: PaywallTrigger.quiz);
        if (mounted) setState(() {});
      } else if (mounted) {
        showGlowToast(
          context,
          message: 'Finish the first lesson of $categoryName to unlock '
              'its challenge.',
          icon: Icons.lock_rounded,
          color: GlowColors.branch(section.colorIndex),
        );
      }
      return;
    }

    // Check internet connectivity first
    if (!mounted) return;
    final hasInternet = await _checkConnectivity();
    
    if (!hasInternet) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No internet connection. Please check your connection and try again.'),
          duration: Duration(seconds: 3),
        ),
      );
      return;
    }

    // Show loading indicator
    if (!mounted) return;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const CustomDialog(
        title: 'Loading Quiz',
        message: 'Please wait while we prepare your questions...',
        showCloseButton: false,
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 8),
          child: CircularProgressIndicator(color: GlowColors.glow),
        ),
      ),
    );

    try {
      // Load the revive video before the quiz starts. Pro revives
      // without a video, so Pro users skip the download and the wait.
      String? adError;
      if (!purchaseService.isPro.value) {
        await rewardedAdService.loadRewardedAd(
          onAdFailed: (error) {
            adError = error;
          },
        );

        // Wait a bit for ad to load
        await Future.delayed(const Duration(seconds: 2));
      }

      // Load all quiz questions from the category
      final questions = await _loadCategoryQuizQuestions(items);

      if (!mounted) return;
      Navigator.of(context).pop(); // Close loading dialog

      if (questions.isEmpty) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'No quiz questions available for $categoryName',
            ),
            duration: const Duration(seconds: 3),
          ),
        );
        return;
      }

      // Show ad loading error if applicable
      if (adError != null && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Content loading failed. Please try after some time.'),
            duration: const Duration(seconds: 3),
          ),
        );
      }

      // Navigate to quiz screen
      if (!mounted) return;
      final result = await Navigator.of(context).push<QuizResult>(
        MaterialPageRoute(
          builder: (context) => QuizScreen(
            questions: questions,
            timerDurationSeconds: 30,
            accent: GlowColors.branch(section.colorIndex),
            title: categoryName,
          ),
        ),
      );

      // Award XP for the finished challenge
      if (result != null && mounted) {
        final gain = performanceService.awardQuizXp(result.score);
        setState(() {});
        await celebrateXp(
          context,
          gain,
          reason: '${result.correctAnswers}/${result.totalQuestions} correct',
          color: GlowColors.branch(section.colorIndex),
        );
      }
    } catch (e) {
      if (!mounted) return;
      Navigator.of(context).pop(); // Close loading dialog
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error loading quiz: $e'),
          duration: const Duration(seconds: 3),
        ),
      );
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
    purchaseService.isPro.addListener(_onProChanged);
  }

  void _onProChanged() {
    if (mounted) setState(() {});
  }

  Future<void> _loadCatalogSections() async {
    try {
      final sections = await catalogService.loadCatalogSections();
      if (!mounted) return;
      setState(() {
        _catalogSections = sections;
        _isLoadingCatalog = false;
        if (!_expandedInitialised) {
          _expandedInitialised = true;
          // Open the first branch that still has lessons to finish.
          for (final section in sections) {
            final done = section.items.every(
              (i) => performanceService.isRead(
                topicId: i.topicId,
                assetPath: i.assetPath,
              ),
            );
            if (!done) {
              _expanded.add(section.title);
              break;
            }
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
    _saveTimer = Timer(const Duration(milliseconds: 400), () {
      _saveScrollOffset();
    });
  }

  Future<void> _loadScrollOffset() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final double? offset = prefs.getDouble(_prefsScrollKey);
      if (offset != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (_scrollController.hasClients) {
            final max = _scrollController.position.maxScrollExtent;
            final pos = offset.clamp(0.0, max);
            _scrollController.jumpTo(pos);
          }
        });
      }
    } catch (e) {
      // ignore: avoid_print
      print('Error loading scroll offset: $e');
    }
  }

  Future<void> _saveScrollOffset() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setDouble(_prefsScrollKey, _scrollController.offset);
    } catch (e) {
      // ignore: avoid_print
      print('Error saving scroll offset: $e');
    }
  }

  @override
  void dispose() {
    _saveTimer?.cancel();
    _saveScrollOffset();
    purchaseService.isPro.removeListener(_onProChanged);
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  bool _matchesFilters(CatalogItem item) {
    final query = _searchQuery.trim().toLowerCase();
    return query.isEmpty ||
        item.name.toLowerCase().contains(query) ||
        item.category.toLowerCase().contains(query) ||
        item.type.toLowerCase().contains(query) ||
        item.level.toLowerCase().contains(query) ||
        (item.description?.toLowerCase().contains(query) ?? false);
  }

  List<CatalogSection> get _filteredSections {
    return _catalogSections
        .map(
          (section) =>
              section.copyWithItems(section.items.where(_matchesFilters).toList()),
        )
        .where((section) => section.items.isNotEmpty)
        .toList();
  }

  /// Branch that each lesson belongs to (first one wins).
  Map<String, CatalogSection> get _sectionByItemKey {
    final map = <String, CatalogSection>{};
    for (final section in _catalogSections) {
      for (final item in section.items) {
        map.putIfAbsent(item.topicId ?? item.assetPath, () => section);
      }
    }
    return map;
  }

  /// Earlier lessons are finished (manifest prerequisites).
  bool _prerequisitesMet(CatalogItem item) => premiumAccess
      .missingPrerequisites(topicId: item.topicId, assetPath: item.assetPath)
      .isEmpty;

  /// Behind Pro for this user.
  bool _isProLocked(CatalogItem item) => premiumAccess.isTopicLocked(
        topicId: item.topicId,
        assetPath: item.assetPath,
      );

  /// Can be opened now: not behind Pro and earlier lessons finished.
  bool _canOpen(CatalogItem item) =>
      premiumAccess.isOpen(topicId: item.topicId, assetPath: item.assetPath);

  List<CatalogItem> get _continueLearningItems {
    final seenIds = <String>{};
    final items = <CatalogItem>[];

    for (final section in _catalogSections) {
      for (final item in section.items) {
        final key = item.topicId ?? item.assetPath;
        if (!seenIds.add(key) || item.isLegacy) {
          continue;
        }
        final isRead = performanceService.isRead(
          topicId: item.topicId,
          assetPath: item.assetPath,
        );
        final prerequisitesMet = _prerequisitesMet(item);
        if (!isRead &&
            prerequisitesMet &&
            !_isProLocked(item) &&
            _matchesFilters(item)) {
          items.add(item);
        }
      }
    }

    return items.take(6).toList();
  }

  int _readCount(CatalogSection section) => section.items
      .where(
        (item) => performanceService.isRead(
          topicId: item.topicId,
          assetPath: item.assetPath,
        ),
      )
      .length;

  Future<bool> _confirmClear() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => CustomDialog(
        title: 'Reset progress?',
        message:
            'This clears your lessons, XP, level, streak and scroll position. It cannot be undone.',
        icon: Icons.restart_alt_rounded,
        iconColor: GlowColors.pink,
        primaryButtonText: 'Reset',
        onPrimaryPressed: () => Navigator.of(ctx).pop(true),
        secondaryButtonText: 'Cancel',
        onSecondaryPressed: () => Navigator.of(ctx).pop(false),
      ),
    );
    if (confirm == true) {
      widget.onClear();
      return true;
    }
    return false;
  }

  Future<void> _openSettings() async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => SettingsScreen(onResetProgress: _confirmClear),
      ),
    );
    if (mounted) setState(() {});
  }

  Future<void> _openPaywall() async {
    await showPaywall(context);
    if (mounted) setState(() {});
  }

  /// Day-pass banner, or a Go Pro card for free users.
  Widget? _buildProCard() {
    if (!premiumAccess.enabled) return null;
    final pass = purchaseService.passUntil;
    if (pass != null && !purchaseService.hasLastingPro) {
      return DayPassBanner(until: pass, onTap: _openPaywall);
    }
    if (purchaseService.isPro.value) return null;
    return GoProCard(onTap: _openPaywall);
  }

  @override
  Widget build(BuildContext context) {
    final filteredSections = _filteredSections;
    final continueLearning = _continueLearningItems;
    final sectionByItem = _sectionByItemKey;
    final isSearching = _searchQuery.trim().isNotEmpty;
    final proCard = _buildProCard();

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
                      Text('Learn Flutter', style: GlowText.display()),
                      const SizedBox(height: 4),
                      Text(
                        'Grow your skills one glowing lesson at a time',
                        style: GlowText.caption(size: 14),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                EntranceAnimation(index: 1, child: _buildPlayerCard()),
                if (proCard != null) ...[
                  const SizedBox(height: 12),
                  EntranceAnimation(index: 2, child: proCard),
                ],
                if (!_isLoadingCatalog && _catalogLoadError == null) ...[
                  const SizedBox(height: 12),
                  EntranceAnimation(index: 2, child: _buildCourseMapCard()),
                ],
                const SizedBox(height: 16),
                EntranceAnimation(index: 3, child: _buildSearchField()),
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
                    '+${PerformanceService.lessonXp} XP each',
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
                  separatorBuilder: (_, __) => const SizedBox(width: 12),
                  itemBuilder: (context, index) {
                    final item = continueLearning[index];
                    final section = sectionByItem[item.topicId ?? item.assetPath];
                    final style = section == null
                        ? const BranchStyle(GlowColors.glow, Icons.explore_rounded)
                        : BranchStyle.of(section);
                    return EntranceAnimation(
                      index: index,
                      child: _buildUpNextCard(item, style, isFirst: index == 0),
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
                'Learning paths',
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
                        ? SliverToBoxAdapter(child: _buildEmptySearch())
                        : SliverList(
                            delegate: SliverChildBuilderDelegate(
                              (context, index) {
                                final section = filteredSections[index];
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 16),
                                  child: EntranceAnimation(
                                    index: index,
                                    child: _buildBranchCard(
                                      section,
                                      expanded: isSearching ||
                                          _expanded.contains(section.title),
                                    ),
                                  ),
                                );
                              },
                              childCount: filteredSections.length,
                            ),
                          ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopBar() {
    final streak = performanceService.streak;
    return Row(
      children: [
        const IconTile(
          icon: Icons.flutter_dash,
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
          value: '${performanceService.xp}',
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
          icon: Icons.ios_share_rounded,
          tooltip: 'Share app',
          onPressed: () => appShareService.shareApp(context),
        ),
        const SizedBox(width: 8),
        GlowIconButton(
          icon: Icons.settings_rounded,
          tooltip: 'Settings',
          onPressed: _openSettings,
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
      accent: GlowColors.cyan,
      padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
      onTap: _openCourseMap,
      child: Row(
        children: [
          const IconTile(
            icon: Icons.hub_rounded,
            color: GlowColors.cyan,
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
                  'See how Dart and Flutter connect and follow the route.',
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
    final total = _catalogSections.fold<int>(0, (sum, s) => sum + s.items.length);
    final read = _catalogSections.fold<int>(0, (sum, s) => sum + _readCount(s));
    final questDone = p.activeToday;

    return GlassCard(
      accent: GlowColors.glow,
      glowing: true,
      onTap: widget.onOpenPerformance,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              GlowRing(
                value: p.levelProgress,
                size: 64,
                stroke: 6,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('LV', style: GlowText.label(size: 9, color: GlowColors.mistMuted)),
                    Text('${p.level}', style: GlowText.number(size: 22)),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(p.rankTitle, style: GlowText.title(size: 20)),
                    const SizedBox(height: 2),
                    Text(
                      '${p.xpIntoLevel} / ${PerformanceService.xpPerLevel} XP to level ${p.level + 1}',
                      style: GlowText.caption(),
                    ),
                    const SizedBox(height: 8),
                    GlowProgressBar(value: p.levelProgress, height: 6),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.chevron_right_rounded, color: GlowColors.mistMuted),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: GlowColors.deepNight.withValues(alpha: 0.35),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: GlowColors.border),
            ),
            child: Row(
              children: [
                IconTile(
                  icon: questDone ? Icons.check_rounded : Icons.flag_rounded,
                  color: questDone ? GlowColors.glow : GlowColors.gold,
                  size: 34,
                  filled: questDone,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('DAILY QUEST', style: GlowText.label(size: 10, color: GlowColors.gold)),
                      Text(
                        questDone
                            ? 'Done for today — streak saved!'
                            : 'Finish 1 lesson to grow your streak',
                        style: GlowText.body(size: 13),
                      ),
                    ],
                  ),
                ),
                GlowPill(
                  text: '$read/$total',
                  icon: Icons.menu_book_rounded,
                  color: GlowColors.cyan,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchField() {
    return TextField(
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
    );
  }

  Widget _buildEmptySearch() {
    return GlassCard(
      child: Column(
        children: [
          const IconTile(icon: Icons.search_off_rounded, color: GlowColors.violet, size: 56),
          const SizedBox(height: 12),
          Text('Nothing glows here', style: GlowText.title(size: 18)),
          const SizedBox(height: 4),
          Text(
            'No topics match your search. Try another word.',
            textAlign: TextAlign.center,
            style: GlowText.caption(),
          ),
        ],
      ),
    );
  }

  Widget _buildUpNextCard(CatalogItem item, BranchStyle style, {required bool isFirst}) {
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
                  '+${PerformanceService.lessonXp} XP',
                  style: GlowText.caption(size: 12, color: GlowColors.gold),
                ),
                if (item.estimatedMinutes != null) ...[
                  const SizedBox(width: 10),
                  const Icon(Icons.schedule_rounded, size: 14, color: GlowColors.mistMuted),
                  const SizedBox(width: 3),
                  Text('${item.estimatedMinutes} min', style: GlowText.caption(size: 12)),
                ],
                const Spacer(),
                Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: style.color,
                    boxShadow: [
                      BoxShadow(color: style.color.withValues(alpha: 0.5), blurRadius: 10),
                    ],
                  ),
                  child: const Icon(Icons.play_arrow_rounded, size: 20, color: GlowColors.deepNight),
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
    final xpLeft = (total - readCount) * PerformanceService.lessonXp;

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
                        GlowPill(text: section.level!, color: levelColor(section.level!)),
                        const SizedBox(width: 8),
                      ],
                      GlowPill(
                        text: '$readCount/$total lessons',
                        color: color,
                        icon: Icons.menu_book_rounded,
                      ),
                      const SizedBox(width: 8),
                      if (section.items.any(_isProLocked)) ...[
                        const ProBadge(compact: true),
                        const SizedBox(width: 8),
                      ],
                      if (!complete)
                        Flexible(
                          child: Text(
                            '+$xpLeft XP',
                            overflow: TextOverflow.ellipsis,
                            style: GlowText.caption(size: 12, color: GlowColors.gold),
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
                                  const Divider(height: 1, indent: 64, endIndent: 12),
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
                          trailing: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: GlowColors.deepNight.withValues(alpha: 0.18),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              '40 Q',
                              style: GlowText.caption(size: 12, color: GlowColors.deepNight)
                                  .copyWith(fontWeight: FontWeight.w800),
                            ),
                          ),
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
    final isRead = performanceService.isRead(
      topicId: item.topicId,
      assetPath: item.assetPath,
    );
    final proLocked = _isProLocked(item);
    final locked = !isRead && !proLocked && !_prerequisitesMet(item);
    final meta = [
      if (!item.isLegacy) item.level,
      item.type,
      if (item.estimatedMinutes != null) '${item.estimatedMinutes} min',
    ].join(' · ');

    return Pressable(
      pressedScale: 0.98,
      onTap: () => widget.onOpenWidget(item, color),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
        child: Row(
          children: [
            IconTile(
              text: isRead ? null : '${index + 1}',
              icon: isRead
                  ? Icons.check_rounded
                  : locked
                      ? Icons.lock_rounded
                      : null,
              color: locked ? GlowColors.mistFaint : color,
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
                    locked
                        ? 'Locked · finish earlier lessons'
                        : proLocked
                            ? 'Pro lesson · free preview'
                            : meta,
                    style: GlowText.caption(size: 12),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            if (isRead)
              Icon(Icons.verified_rounded, color: color, size: 22)
            else if (proLocked)
              const ProBadge()
            else
              GlowPill(
                text: '+${PerformanceService.lessonXp}',
                icon: Icons.bolt_rounded,
                color: locked ? GlowColors.mistFaint : GlowColors.gold,
              ),
          ],
        ),
      ),
    );
  }
}

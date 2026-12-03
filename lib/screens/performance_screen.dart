import 'package:flutter/material.dart';

import '../models/catalog_section.dart';
import '../services/achievement_service.dart';
import '../services/analytics_service.dart';
import '../services/app_config_service.dart';
import '../services/app_share_service.dart';
import '../services/catalog_service.dart';
import '../services/performance_service.dart';
import '../theme/branch_style.dart';
import '../theme/glow_theme.dart';
import '../widgets/banner_ad_widget.dart';
import '../widgets/glow_widgets.dart';

class PerformanceScreen extends StatefulWidget {
  const PerformanceScreen({super.key});

  @override
  State<PerformanceScreen> createState() => _PerformanceScreenState();
}

class _PerformanceScreenState extends State<PerformanceScreen> {
  late Future<List<CatalogSection>> _sectionsFuture;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  int _totalLessons = 0;
  int _readLessons = 0;
  int _avgScore = 0;
  int _quizzesTaken = 0;

  @override
  void initState() {
    super.initState();
    _sectionsFuture = catalogService.loadCatalogSections().then((sections) {
      int total = 0, read = 0, scoreSum = 0, scoreCount = 0;
      for (final section in sections) {
        for (final item in section.items) {
          total++;
          if (_isRead(item)) read++;
          final score = _scoreOf(item);
          if (score != null) {
            scoreCount++;
            scoreSum += score;
          }
        }
      }
      if (mounted) {
        setState(() {
          _totalLessons = total;
          _readLessons = read;
          _quizzesTaken = scoreCount;
          _avgScore = scoreCount > 0 ? scoreSum ~/ scoreCount : 0;
        });
      }
      return sections;
    });
    analyticsService.logScreenView('performance');
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  bool _isRead(CatalogItem item) => performanceService.isRead(
        topicId: item.topicId,
        assetPath: item.assetPath,
      );

  int? _scoreOf(CatalogItem item) => performanceService.getQuizScore(
        topicId: item.topicId,
        assetPath: item.assetPath,
      );

  bool _matchesFilters(CatalogItem item) {
    final query = _searchQuery.trim().toLowerCase();
    return query.isEmpty ||
        item.name.toLowerCase().contains(query) ||
        item.category.toLowerCase().contains(query) ||
        item.level.toLowerCase().contains(query) ||
        item.type.toLowerCase().contains(query) ||
        (item.description?.toLowerCase().contains(query) ?? false);
  }

  List<CatalogSection> _filterSections(List<CatalogSection> sections) =>
      sections
          .map((s) => s.copyWithItems(s.items.where(_matchesFilters).toList()))
          .where((s) => s.items.isNotEmpty)
          .toList();

  void _shareProgress() {
    final readPct =
        _totalLessons > 0 ? (_readLessons / _totalLessons * 100).round() : 0;
    final streak = performanceService.streakCount;
    final levelName = performanceService.levelName;
    final extra = StringBuffer(
      'I\'ve completed $readPct% of ${appConfigService.config.appName} lessons'
      ' ($_readLessons/$_totalLessons)',
    );
    if (_avgScore > 0) extra.write(' with an avg quiz score of $_avgScore%');
    if (streak > 0) extra.write('. $streak-day learning streak');
    extra.write('. Level: $levelName. Can you keep up?');
    appShareService.shareApp(context, extraText: extra.toString());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: const SafeArea(
        top: false,
        child: BannerAdWidget(),
      ),
      body: GlowBackground(
        child: SafeArea(
          bottom: false,
          child: FutureBuilder<List<CatalogSection>>(
            future: _sectionsFuture,
            builder: (context, snapshot) {
              final sections = snapshot.data ?? const <CatalogSection>[];
              final filtered = _filterSections(sections);

              return CustomScrollView(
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
                            GlowIconButton(
                              icon: Icons.ios_share_rounded,
                              tooltip: 'Share progress',
                              onPressed: _shareProgress,
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        EntranceAnimation(
                          child: Text(
                            'My progress',
                            style: GlowText.display(),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Every lesson and quiz makes your glow stronger',
                          style: GlowText.caption(size: 14),
                        ),
                        const SizedBox(height: 20),
                        EntranceAnimation(index: 1, child: _buildLevelCard()),
                        const SizedBox(height: 14),
                        EntranceAnimation(index: 2, child: _buildStatsRow()),
                        const SizedBox(height: 26),
                        EntranceAnimation(
                          index: 3,
                          child: _buildAchievementsSection(),
                        ),
                        const SizedBox(height: 26),
                        SectionLabel(
                          'Branches',
                          trailing: Text(
                            '$_readLessons/$_totalLessons lessons',
                            style: GlowText.caption(size: 12),
                          ),
                        ),
                        TextField(
                          controller: _searchController,
                          onChanged: (v) => setState(() => _searchQuery = v),
                          style: GlowText.body(size: 15),
                          decoration: InputDecoration(
                            hintText: 'Search your progress',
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
                        const SizedBox(height: 16),
                      ]),
                    ),
                  ),
                  if (snapshot.connectionState != ConnectionState.done)
                    const SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.all(32),
                        child: Center(child: CircularProgressIndicator()),
                      ),
                    )
                  else if (snapshot.hasError)
                    SliverPadding(
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                      sliver: SliverToBoxAdapter(
                        child: GlassCard(
                          child: Text(
                            'Failed to load progress data: ${snapshot.error}',
                            textAlign: TextAlign.center,
                            style: GlowText.body(size: 14),
                          ),
                        ),
                      ),
                    )
                  else if (filtered.isEmpty)
                    SliverPadding(
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                      sliver: SliverToBoxAdapter(
                        child: GlassCard(
                          child: Text(
                            'No progress entries match your search.',
                            textAlign: TextAlign.center,
                            style: GlowText.caption(size: 14),
                          ),
                        ),
                      ),
                    )
                  else
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(18, 0, 18, 32),
                      sliver: SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (context, index) => Padding(
                            padding: const EdgeInsets.only(bottom: 14),
                            child: EntranceAnimation(
                              index: index,
                              child: _BranchProgressCard(
                                section: filtered[index],
                                isRead: _isRead,
                                scoreOf: _scoreOf,
                                initiallyExpanded:
                                    _searchQuery.trim().isNotEmpty,
                              ),
                            ),
                          ),
                          childCount: filtered.length,
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildLevelCard() {
    final p = performanceService;
    final level = p.level;
    final isMaxLevel = level >= xpThresholds.length - 1;
    final progress = isMaxLevel ? 1.0 : p.levelProgress;

    return GlassCard(
      accent: GlowColors.glow,
      glowing: true,
      child: Column(
        children: [
          Row(
            children: [
              GlowRing(
                value: progress,
                size: 92,
                stroke: 7,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'LEVEL',
                      style: GlowText.label(size: 9, color: GlowColors.mistMuted),
                    ),
                    Text('${level + 1}', style: GlowText.number(size: 30)),
                  ],
                ),
              ),
              const SizedBox(width: 18),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(p.levelName, style: GlowText.title(size: 24)),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(
                          Icons.bolt_rounded,
                          size: 18,
                          color: GlowColors.gold,
                        ),
                        const SizedBox(width: 2),
                        Text(
                          '${p.totalXp} XP',
                          style: GlowText.number(
                            size: 16,
                            color: GlowColors.gold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      isMaxLevel
                          ? 'Max level reached!'
                          : '${p.xpToNextLevel} XP to '
                              '${levelNames[level + 1]}',
                      style: GlowText.caption(),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          // Level road: one node per level.
          Row(
            children: List.generate(levelNames.length * 2 - 1, (i) {
              if (i.isOdd) {
                final reached = (i ~/ 2) < level;
                return Expanded(
                  child: Container(
                    height: 3,
                    decoration: BoxDecoration(
                      color: reached ? GlowColors.glow : GlowColors.mossLight,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                );
              }
              final idx = i ~/ 2;
              final reached = idx <= level;
              return Tooltip(
                message: '${levelNames[idx]} · ${xpThresholds[idx]} XP',
                child: Container(
                  width: 26,
                  height: 26,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: reached ? GlowColors.glow : GlowColors.moss,
                    border: Border.all(
                      color: reached ? GlowColors.glow : GlowColors.border,
                    ),
                    boxShadow: idx == level
                        ? [
                            BoxShadow(
                              color: GlowColors.glow.withValues(alpha: 0.6),
                              blurRadius: 12,
                            ),
                          ]
                        : null,
                  ),
                  child: Text(
                    '${idx + 1}',
                    style: GlowText.number(
                      size: 12,
                      color: reached ? GlowColors.deepNight : GlowColors.mistFaint,
                    ),
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsRow() {
    final readPct =
        _totalLessons > 0 ? (_readLessons / _totalLessons * 100).round() : 0;
    final streak = performanceService.streakCount;
    return Row(
      children: [
        _StatTile(
          icon: Icons.menu_book_rounded,
          color: GlowColors.cyan,
          value: '$readPct%',
          label: 'Lessons',
        ),
        const SizedBox(width: 10),
        _StatTile(
          icon: Icons.sports_esports_rounded,
          color: GlowColors.violet,
          value: _quizzesTaken == 0 ? '–' : '$_avgScore%',
          label: 'Avg quiz',
        ),
        const SizedBox(width: 10),
        _StatTile(
          icon: Icons.local_fire_department_rounded,
          color: streak > 0 ? GlowColors.orange : GlowColors.mistFaint,
          value: '$streak',
          label: streak == 1 ? 'Day streak' : 'Days streak',
        ),
      ],
    );
  }

  Widget _buildAchievementsSection() {
    final unlocked = achievementService.unlockedIds;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionLabel(
          'Achievements',
          trailing: Text(
            '${unlocked.length}/${allAchievements.length}',
            style: GlowText.caption(size: 12, color: GlowColors.gold),
          ),
        ),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          itemCount: allAchievements.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 0.82,
          ),
          itemBuilder: (context, index) {
            final a = allAchievements[index];
            final on = unlocked.contains(a.id);
            final color = GlowColors.branch(index);
            return Tooltip(
              message: a.description,
              triggerMode: TooltipTriggerMode.tap,
              child: GlassCard(
                accent: on ? color : null,
                glowing: on,
                padding: const EdgeInsets.all(10),
                radius: 20,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconTile(
                      icon: on ? a.icon : Icons.lock_rounded,
                      color: on ? color : GlowColors.mistFaint,
                      size: 46,
                      filled: on,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      a.name,
                      maxLines: 2,
                      textAlign: TextAlign.center,
                      overflow: TextOverflow.ellipsis,
                      style: GlowText.caption(
                        size: 12,
                        color: on ? GlowColors.mist : GlowColors.mistFaint,
                      ).copyWith(fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String value;
  final String label;

  const _StatTile({
    required this.icon,
    required this.color,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GlassCard(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
        radius: 20,
        child: Column(
          children: [
            IconTile(icon: icon, color: color, size: 36),
            const SizedBox(height: 8),
            Text(value, style: GlowText.number(size: 20)),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GlowText.caption(size: 11),
            ),
          ],
        ),
      ),
    );
  }
}

class _BranchProgressCard extends StatefulWidget {
  final CatalogSection section;
  final bool Function(CatalogItem) isRead;
  final int? Function(CatalogItem) scoreOf;
  final bool initiallyExpanded;

  const _BranchProgressCard({
    required this.section,
    required this.isRead,
    required this.scoreOf,
    required this.initiallyExpanded,
  });

  @override
  State<_BranchProgressCard> createState() => _BranchProgressCardState();
}

class _BranchProgressCardState extends State<_BranchProgressCard> {
  late bool _expanded = widget.initiallyExpanded;

  @override
  Widget build(BuildContext context) {
    final section = widget.section;
    final style = BranchStyle.of(section);
    final color = style.color;
    final items = section.items;
    final read = items.where(widget.isRead).length;
    final progress = items.isEmpty ? 0.0 : read / items.length;
    final complete = items.isNotEmpty && read == items.length;

    return GlassCard(
      accent: color,
      glowing: complete,
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          Pressable(
            pressedScale: 0.99,
            onTap: () => setState(() => _expanded = !_expanded),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  IconTile(
                    icon: complete ? Icons.emoji_events_rounded : style.icon,
                    color: color,
                    size: 46,
                    filled: complete,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(section.title, style: GlowText.title(size: 17)),
                        const SizedBox(height: 8),
                        GlowProgressBar(
                          value: progress,
                          color: color,
                          height: 6,
                          showKnob: false,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '$read/${items.length} lessons · '
                          '${(progress * 100).round()}%',
                          style: GlowText.caption(size: 12),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  AnimatedRotation(
                    turns: _expanded ? 0.5 : 0,
                    duration: const Duration(milliseconds: 250),
                    child: const Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: GlowColors.mistMuted,
                    ),
                  ),
                ],
              ),
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOutCubic,
            alignment: Alignment.topCenter,
            child: !_expanded
                ? const SizedBox(width: double.infinity)
                : Padding(
                    padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                    child: Container(
                      decoration: BoxDecoration(
                        color: GlowColors.deepNight.withValues(alpha: 0.35),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: GlowColors.border),
                      ),
                      child: Column(
                        children: [
                          for (var i = 0; i < items.length; i++) ...[
                            if (i > 0)
                              const Divider(
                                height: 1,
                                indent: 52,
                                endIndent: 12,
                              ),
                            _buildRow(items[i], color),
                          ],
                        ],
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildRow(CatalogItem item, Color color) {
    final read = widget.isRead(item);
    final score = widget.scoreOf(item);
    final scoreColor = score == null
        ? GlowColors.mistFaint
        : score >= 80
            ? GlowColors.glow
            : score >= 50
                ? GlowColors.gold
                : GlowColors.pink;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Row(
        children: [
          IconTile(
            icon: read ? Icons.check_rounded : Icons.circle_outlined,
            color: read ? color : GlowColors.mistFaint,
            size: 30,
            filled: read,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              item.name,
              style: GlowText.body(
                size: 14,
                weight: FontWeight.w700,
                color: read ? GlowColors.mist : GlowColors.mistMuted,
              ),
            ),
          ),
          const SizedBox(width: 8),
          GlowPill(
            text: score == null ? 'No quiz' : '$score%',
            icon: score == null ? null : Icons.sports_esports_rounded,
            color: scoreColor,
          ),
        ],
      ),
    );
  }
}

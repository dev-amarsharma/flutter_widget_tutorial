import 'package:flutter/material.dart';
import '../models/catalog_section.dart';
import '../services/catalog_service.dart';
import '../services/app_share_service.dart';
import '../services/performance_service.dart';
import '../theme/branch_style.dart';
import '../theme/glow_theme.dart';
import '../widgets/banner_ad_widget.dart';
import '../widgets/glow_widgets.dart';
import '../widgets/rewards.dart';

class PerformanceScreen extends StatefulWidget {
  const PerformanceScreen({super.key});

  @override
  State<PerformanceScreen> createState() => _PerformanceScreenState();
}

class _PerformanceScreenState extends State<PerformanceScreen> {
  late Future<List<CatalogSection>> _sectionsFuture;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  final Set<String> _expanded = {};

  @override
  void initState() {
    super.initState();
    _sectionsFuture = catalogService.loadCatalogSections();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  bool _matchesFilters(CatalogItem item) {
    final query = _searchQuery.trim().toLowerCase();
    return query.isEmpty ||
        item.name.toLowerCase().contains(query) ||
        item.category.toLowerCase().contains(query) ||
        item.level.toLowerCase().contains(query) ||
        item.type.toLowerCase().contains(query) ||
        (item.description?.toLowerCase().contains(query) ?? false);
  }

  List<CatalogSection> _filterSections(List<CatalogSection> sections) {
    return sections
        .map((section) =>
            section.copyWithItems(section.items.where(_matchesFilters).toList()))
        .where((section) => section.items.isNotEmpty)
        .toList();
  }

  bool _isRead(CatalogItem item) =>
      performanceService.isRead(topicId: item.topicId, assetPath: item.assetPath);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: const SafeArea(
        top: false,
        child: BannerAdWidget(),
      ),
      body: GlowBackground(
        accent: GlowColors.gold,
        child: SafeArea(
          bottom: false,
          child: FutureBuilder<List<CatalogSection>>(
            future: _sectionsFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState != ConnectionState.done) {
                return const Center(child: CircularProgressIndicator());
              }

              if (snapshot.hasError) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Text(
                      'Failed to load progress data: ${snapshot.error}',
                      textAlign: TextAlign.center,
                      style: GlowText.body(size: 14),
                    ),
                  ),
                );
              }

              final sections = snapshot.data ?? const <CatalogSection>[];
              final filteredSections = _filterSections(sections);

              int totalLessons = 0;
              int readCount = 0;
              int attemptedQuizzes = 0;
              int totalScore = 0;
              int completedBranches = 0;

              for (final section in sections) {
                totalLessons += section.items.length;
                final read = section.items.where(_isRead).length;
                readCount += read;
                if (section.items.isNotEmpty && read == section.items.length) {
                  completedBranches++;
                }
                for (final item in section.items) {
                  final score = performanceService.getQuizScore(
                    topicId: item.topicId,
                    assetPath: item.assetPath,
                  );
                  if (score != null) {
                    attemptedQuizzes++;
                    totalScore += score;
                  }
                }
              }

              final averageScore =
                  attemptedQuizzes > 0 ? totalScore / attemptedQuizzes : 0.0;
              final achievements =
                  computeAchievements(completedBranches: completedBranches);
              final unlocked = achievements.where((a) => a.unlocked).length;

              return ListView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(18, 14, 18, 32),
                children: [
                  Row(
                    children: [
                      GlowIconButton(
                        icon: Icons.chevron_left_rounded,
                        tooltip: 'Back',
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                      const Spacer(),
                      GlowIconButton(
                        icon: Icons.ios_share_rounded,
                        tooltip: 'Share app',
                        onPressed: () {
                          appShareService.shareApp(
                            context,
                            extraText:
                                'I reached level ${performanceService.level} learning Flutter in this app!',
                          );
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Text('My progress', style: GlowText.display()),
                  const SizedBox(height: 4),
                  Text('Every lesson makes the glade glow brighter',
                      style: GlowText.caption(size: 14)),
                  const SizedBox(height: 20),
                  EntranceAnimation(child: _buildHeroCard()),
                  const SizedBox(height: 12),
                  EntranceAnimation(
                    index: 1,
                    child: Row(
                      children: [
                        Expanded(
                          child: _buildStatTile(
                            icon: Icons.menu_book_rounded,
                            color: GlowColors.cyan,
                            value: '$readCount/$totalLessons',
                            label: 'Lessons read',
                            progress: totalLessons == 0 ? 0 : readCount / totalLessons,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildStatTile(
                            icon: Icons.emoji_events_rounded,
                            color: GlowColors.gold,
                            value: '${averageScore.round()}%',
                            label: 'Avg quiz score',
                            progress: averageScore / 100,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  EntranceAnimation(
                    index: 2,
                    child: Row(
                      children: [
                        Expanded(
                          child: _buildStatTile(
                            icon: Icons.local_fire_department_rounded,
                            color: GlowColors.orange,
                            value: '${performanceService.streak} days',
                            label: 'Best: ${performanceService.bestStreak} days',
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildStatTile(
                            icon: Icons.sports_esports_rounded,
                            color: GlowColors.violet,
                            value: '${performanceService.quizzesPlayed}',
                            label: 'Quizzes played',
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 26),
                  SectionLabel(
                    'Badges',
                    trailing: Text('$unlocked/${achievements.length}',
                        style: GlowText.caption(size: 12, color: GlowColors.gold)),
                  ),
                  EntranceAnimation(index: 3, child: _buildBadgeGrid(achievements)),
                  const SizedBox(height: 26),
                  SectionLabel(
                    'Branches',
                    trailing: Text('$completedBranches mastered',
                        style: GlowText.caption(size: 12)),
                  ),
                  TextField(
                    controller: _searchController,
                    onChanged: (value) => setState(() => _searchQuery = value),
                    style: GlowText.body(size: 15),
                    decoration: InputDecoration(
                      hintText: 'Search topics, categories, or levels',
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
                  const SizedBox(height: 14),
                  if (filteredSections.isEmpty)
                    GlassCard(
                      child: Text(
                        'No progress entries match the current search.',
                        textAlign: TextAlign.center,
                        style: GlowText.body(size: 14),
                      ),
                    )
                  else
                    ...filteredSections.map(
                      (section) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _buildBranchSection(section),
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

  Widget _buildHeroCard() {
    final p = performanceService;
    return GlassCard(
      accent: GlowColors.glow,
      glowing: true,
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          GlowRing(
            value: p.levelProgress,
            size: 92,
            stroke: 7,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('LEVEL', style: GlowText.label(size: 9, color: GlowColors.mistMuted)),
                Text('${p.level}', style: GlowText.number(size: 32)),
              ],
            ),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(p.rankTitle, style: GlowText.title(size: 21)),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.bolt_rounded, size: 16, color: GlowColors.gold),
                    Text('${p.xp} XP total',
                        style: GlowText.caption(color: GlowColors.gold)),
                  ],
                ),
                const SizedBox(height: 10),
                GlowProgressBar(value: p.levelProgress),
                const SizedBox(height: 6),
                Text(
                  '${PerformanceService.xpPerLevel - p.xpIntoLevel} XP to level ${p.level + 1}',
                  style: GlowText.caption(size: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatTile({
    required IconData icon,
    required Color color,
    required String value,
    required String label,
    double? progress,
  }) {
    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconTile(icon: icon, color: color, size: 40),
          const SizedBox(height: 14),
          Text(value, style: GlowText.title(size: 20)),
          Text(label, style: GlowText.caption(size: 12)),
          if (progress != null) ...[
            const SizedBox(height: 10),
            GlowProgressBar(value: progress, color: color, height: 5, showKnob: false),
          ],
        ],
      ),
    );
  }

  Widget _buildBadgeGrid(List<Achievement> achievements) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const spacing = 10.0;
        final width = (constraints.maxWidth - spacing * 3) / 4;
        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: achievements.map((a) {
            return SizedBox(
              width: width,
              child: Tooltip(
                message: a.description,
                triggerMode: TooltipTriggerMode.tap,
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    color: a.unlocked
                        ? Color.lerp(GlowColors.moss, a.color, 0.18)
                        : GlowColors.moss.withValues(alpha: 0.6),
                    border: Border.all(
                      color: a.unlocked
                          ? a.color.withValues(alpha: 0.55)
                          : GlowColors.border,
                    ),
                    boxShadow: a.unlocked
                        ? [
                            BoxShadow(
                              color: a.color.withValues(alpha: 0.2),
                              blurRadius: 16,
                              spreadRadius: -4,
                            ),
                          ]
                        : null,
                  ),
                  child: Column(
                    children: [
                      Opacity(
                        opacity: a.unlocked ? 1 : 0.5,
                        child: IconTile(
                          icon: a.unlocked ? a.icon : Icons.lock_rounded,
                          color: a.unlocked ? a.color : GlowColors.mistFaint,
                          size: 40,
                          filled: a.unlocked,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        a.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: GlowText.caption(
                          size: 11,
                          color: a.unlocked ? GlowColors.mist : GlowColors.mistFaint,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }

  Widget _buildBranchSection(CatalogSection section) {
    final style = BranchStyle.of(section);
    final color = style.color;
    final items = section.items;
    final read = items.where(_isRead).length;
    final progress = items.isEmpty ? 0.0 : read / items.length;
    final complete = items.isNotEmpty && read == items.length;
    final expanded = _expanded.contains(section.title);

    return GlassCard(
      accent: color,
      glowing: complete,
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          Pressable(
            pressedScale: 0.99,
            onTap: () => setState(() {
              if (!_expanded.remove(section.title)) _expanded.add(section.title);
            }),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  IconTile(
                    icon: complete ? Icons.emoji_events_rounded : style.icon,
                    color: color,
                    size: 44,
                    filled: complete,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(section.title, style: GlowText.title(size: 17)),
                            ),
                            Text('$read/${items.length}',
                                style: GlowText.number(size: 14, color: color)),
                          ],
                        ),
                        const SizedBox(height: 8),
                        GlowProgressBar(
                          value: progress,
                          color: color,
                          height: 5,
                          showKnob: false,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  AnimatedRotation(
                    turns: expanded ? 0.5 : 0,
                    duration: const Duration(milliseconds: 250),
                    child: const Icon(Icons.keyboard_arrow_down_rounded,
                        color: GlowColors.mistMuted),
                  ),
                ],
              ),
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOutCubic,
            alignment: Alignment.topCenter,
            child: !expanded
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
                            if (i > 0) const Divider(height: 1, indent: 56, endIndent: 12),
                            _buildLessonRow(items[i], color),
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

  Widget _buildLessonRow(CatalogItem item, Color color) {
    final isRead = _isRead(item);
    final score = performanceService.getQuizScore(
      topicId: item.topicId,
      assetPath: item.assetPath,
    );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Row(
        children: [
          IconTile(
            icon: isRead ? Icons.check_rounded : Icons.article_outlined,
            color: isRead ? color : GlowColors.mistFaint,
            size: 32,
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
                    size: 14,
                    weight: FontWeight.w700,
                    color: isRead ? GlowColors.mist : GlowColors.mistMuted,
                  ),
                ),
                Text('${item.level} · ${item.type}', style: GlowText.caption(size: 11)),
              ],
            ),
          ),
          if (score != null)
            GlowPill(
              text: '$score%',
              color: _getScoreColor(score),
              icon: score >= 80 ? Icons.star_rounded : null,
            ),
        ],
      ),
    );
  }

  Color _getScoreColor(int score) {
    if (score >= 80) return GlowColors.glow;
    if (score >= 50) return GlowColors.gold;
    return GlowColors.pink;
  }
}

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/catalog_section.dart';
import '../models/curriculum_map.dart';
import '../models/topic_manifest.dart';
import '../services/performance_service.dart';
import '../services/premium_access.dart';
import '../services/topics_manifest_repository.dart';
import '../theme/branch_style.dart';
import '../theme/glow_theme.dart';
import '../widgets/glow_widgets.dart';
import '../widgets/pro_widgets.dart';

typedef OpenLesson = Future<void> Function(CatalogItem item, Color accent);

/// Interactive mind map of the whole course: a radial overview of every
/// branch, the recommended route through the stages, and the bridges that
/// connect topics across branches.
class CourseMapScreen extends StatefulWidget {
  const CourseMapScreen({
    super.key,
    required this.sections,
    required this.onOpenLesson,
  });

  final List<CatalogSection> sections;
  final OpenLesson onOpenLesson;

  @override
  State<CourseMapScreen> createState() => _CourseMapScreenState();
}

/// Everything the map needs, joined from the curriculum map, the topic
/// manifest and the catalog sections.
class _CourseData {
  _CourseData({
    required this.map,
    required this.trackIds,
    required this.trackTitles,
    required this.sectionByTrack,
    required this.itemByTopic,
    required this.trackOfTopic,
    required this.topics,
  });

  final CurriculumMap map;
  final List<String> trackIds;
  final Map<String, String> trackTitles;
  final Map<String, CatalogSection> sectionByTrack;
  final Map<String, CatalogItem> itemByTopic;
  final Map<String, String> trackOfTopic;
  final Map<String, TopicMetadata> topics;

  static Future<_CourseData> load(List<CatalogSection> sections) async {
    final map = await CurriculumMap.load();
    final manifest = await topicsManifestRepository.loadManifest();
    final sectionsByTitle = {for (final s in sections) s.title: s};
    final trackIds = <String>[];
    final titles = <String, String>{};
    final sectionByTrack = <String, CatalogSection>{};
    final itemByTopic = <String, CatalogItem>{};
    final trackOfTopic = <String, String>{};
    for (final track in manifest.tracks) {
      if (!map.tracks.containsKey(track.id)) continue;
      trackIds.add(track.id);
      titles[track.id] = track.title;
      final section = sectionsByTitle[track.title];
      if (section != null) {
        sectionByTrack[track.id] = section;
        for (final item in section.items) {
          if (item.topicId != null) itemByTopic[item.topicId!] = item;
        }
      }
      for (final id in track.topicIds) {
        trackOfTopic[id] = track.id;
      }
    }
    return _CourseData(
      map: map,
      trackIds: trackIds,
      trackTitles: titles,
      sectionByTrack: sectionByTrack,
      itemByTopic: itemByTopic,
      trackOfTopic: trackOfTopic,
      topics: manifest.topicsById,
    );
  }

  Color colorOf(String trackId) {
    final section = sectionByTrack[trackId];
    if (section != null) return BranchStyle.of(section).color;
    return GlowColors.branch(trackIds.indexOf(trackId));
  }

  IconData iconOf(String trackId) {
    final section = sectionByTrack[trackId];
    if (section != null) return BranchStyle.of(section).icon;
    return Icons.hub_rounded;
  }

  /// Short branch name for tight spaces.
  String labelOf(String trackId) {
    final label = map.tracks[trackId]?.label ?? '';
    return label.isNotEmpty ? label : (trackTitles[trackId] ?? trackId);
  }

  String titleOf(String topicId) =>
      topics[topicId]?.title ?? itemByTopic[topicId]?.name ?? topicId;

  bool isDone(String topicId) {
    final item = itemByTopic[topicId];
    return performanceService.isRead(
      topicId: topicId,
      assetPath: item?.assetPath ?? topics[topicId]?.lessonAsset ?? '',
    );
  }

  bool isLocked(String topicId) {
    if (isDone(topicId)) return false;
    final pre = topics[topicId]?.prerequisites ?? const <String>[];
    return !pre.every(isDone);
  }

  List<String> topicsOfTrack(String trackId) => [
    for (final m in map.tracks[trackId]?.modules ?? const <MapModule>[])
      ...m.topicIds,
  ];

  double progressOf(Iterable<String> topicIds) {
    final list = topicIds.toList();
    if (list.isEmpty) return 0;
    return list.where(isDone).length / list.length;
  }

  /// The first unfinished, unlocked lesson along the route.
  String? nextTopic() {
    String? firstOpen;
    for (final stage in map.stages) {
      for (final trackId in stage.trackIds) {
        for (final id in topicsOfTrack(trackId)) {
          if (isDone(id)) continue;
          firstOpen ??= id;
          if (!isLocked(id)) return id;
        }
      }
    }
    return firstOpen;
  }

  int currentStageIndex() {
    for (var i = 0; i < map.stages.length; i++) {
      final ids = map.stages[i].trackIds.expand(topicsOfTrack);
      if (progressOf(ids) < 1) return i;
    }
    return map.stages.length - 1;
  }
}

class _CourseMapScreenState extends State<CourseMapScreen> {
  late Future<_CourseData> _future;
  int _tab = 0;

  @override
  void initState() {
    super.initState();
    _future = _CourseData.load(widget.sections);
  }

  Future<void> _openTopic(_CourseData data, String topicId) async {
    final item = data.itemByTopic[topicId];
    if (item == null) return;
    HapticFeedback.selectionClick();
    final trackId = data.trackOfTopic[topicId];
    final color = trackId == null ? GlowColors.glow : data.colorOf(trackId);
    await widget.onOpenLesson(item, color);
    if (mounted) setState(() {});
  }

  Future<void> _openTrack(_CourseData data, String trackId) async {
    HapticFeedback.selectionClick();
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder:
            (_) => _TrackMapPage(
              data: data,
              trackId: trackId,
              onOpenTopic: (id) => _openTopic(data, id),
            ),
      ),
    );
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GlowBackground(
        child: SafeArea(
          child: FutureBuilder<_CourseData>(
            future: _future,
            builder: (context, snapshot) {
              final data = snapshot.data;
              if (snapshot.hasError) {
                return _MapMessage(
                  icon: Icons.error_outline_rounded,
                  text: 'Could not load the course map.',
                  onBack: () => Navigator.of(context).pop(),
                );
              }
              if (data == null) {
                return const Center(child: CircularProgressIndicator());
              }
              return Column(
                children: [
                  _MapHeader(
                    title: data.map.title,
                    subtitle: data.map.subtitle,
                    onBack: () => Navigator.of(context).pop(),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
                    child: _TabSwitcher(
                      index: _tab,
                      labels: const ['Mind map', 'Route', 'Bridges'],
                      icons: const [
                        Icons.hub_rounded,
                        Icons.route_rounded,
                        Icons.cable_rounded,
                      ],
                      onChanged: (i) {
                        HapticFeedback.selectionClick();
                        setState(() => _tab = i);
                      },
                    ),
                  ),
                  Expanded(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 250),
                      child: switch (_tab) {
                        0 => _OverviewMap(
                          key: const ValueKey('map'),
                          data: data,
                          onOpenTrack: (id) => _openTrack(data, id),
                        ),
                        1 => _RouteView(
                          key: const ValueKey('route'),
                          data: data,
                          onOpenTrack: (id) => _openTrack(data, id),
                          onOpenTopic: (id) => _openTopic(data, id),
                        ),
                        _ => _BridgesView(
                          key: const ValueKey('bridges'),
                          data: data,
                          onOpenTopic: (id) => _openTopic(data, id),
                        ),
                      },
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
}

// ---------------------------------------------------------------------------
// Header & tabs
// ---------------------------------------------------------------------------

class _MapHeader extends StatelessWidget {
  const _MapHeader({
    required this.title,
    required this.subtitle,
    required this.onBack,
    this.accent = GlowColors.glow,
    this.icon = Icons.hub_rounded,
  });

  final String title;
  final String subtitle;
  final VoidCallback onBack;
  final Color accent;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 10, 16, 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GlowIconButton(
            icon: Icons.arrow_back_rounded,
            tooltip: 'Back',
            onPressed: onBack,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(icon, color: accent, size: 20),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GlowText.title(size: 20),
                      ),
                    ),
                  ],
                ),
                if (subtitle.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(subtitle, style: GlowText.caption(size: 12.5)),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TabSwitcher extends StatelessWidget {
  const _TabSwitcher({
    required this.index,
    required this.labels,
    required this.icons,
    required this.onChanged,
  });

  final int index;
  final List<String> labels;
  final List<IconData> icons;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: GlowColors.moss.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: GlowColors.border),
      ),
      child: Row(
        children: [
          for (var i = 0; i < labels.length; i++)
            Expanded(
              child: Pressable(
                onTap: () => onChanged(i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  padding: const EdgeInsets.symmetric(vertical: 9),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color:
                        i == index
                            ? GlowColors.glow.withValues(alpha: 0.16)
                            : Colors.transparent,
                    border: Border.all(
                      color:
                          i == index
                              ? GlowColors.glow.withValues(alpha: 0.6)
                              : Colors.transparent,
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        icons[i],
                        size: 16,
                        color:
                            i == index ? GlowColors.glow : GlowColors.mistMuted,
                      ),
                      const SizedBox(width: 6),
                      // Shrink instead of overflowing with large text sizes.
                      Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            labels[i],
                            maxLines: 1,
                            style: GlowText.label(
                              size: 12,
                              color:
                                  i == index
                                      ? GlowColors.mist
                                      : GlowColors.mistMuted,
                            ),
                          ),
                        ),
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
}

class _MapMessage extends StatelessWidget {
  const _MapMessage({required this.icon, required this.text, this.onBack});

  final IconData icon;
  final String text;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: GlowColors.mistMuted, size: 40),
          const SizedBox(height: 12),
          Text(text, style: GlowText.body(color: GlowColors.mistMuted)),
          if (onBack != null) ...[
            const SizedBox(height: 16),
            TextButton(onPressed: onBack, child: const Text('Go back')),
          ],
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Tab 1: radial overview mind map
// ---------------------------------------------------------------------------

/// Geometry of the radial map, in canvas coordinates.
class _RadialLayout {
  _RadialLayout(this.data) {
    final ids = data.trackIds;
    // Each branch gets a slice proportional to its modules, with a minimum
    // so branches with few modules still have room for their label.
    double weight(String id) =>
        math.max((data.map.tracks[id]?.modules.length ?? 0).toDouble(), 4);
    final total = ids.fold<double>(0, (sum, id) => sum + weight(id));
    final unit = 2 * math.pi / math.max(total, 1);
    var cursor = -math.pi / 2 - weight(ids.isEmpty ? '' : ids.first) * unit / 2;
    for (final id in ids) {
      final modules = data.map.tracks[id]?.modules ?? const <MapModule>[];
      final span = weight(id) * unit;
      // Modules use a slightly narrower fan than the slice, centred in it.
      final fan = math.min(span, modules.length * unit);
      final first = cursor + (span - fan) / 2 + (fan / modules.length) / 2;
      moduleAngles[id] = [
        for (var i = 0; i < modules.length; i++)
          first + i * (fan / modules.length),
      ];
      trackAngle[id] = cursor + span / 2;
      cursor += span;
    }
  }

  static const double size = 900;
  static const Offset center = Offset(size / 2, size / 2);
  static const double centerRadius = 74;
  static const double trackRadius = 190;
  static const double trackNodeRadius = 42;
  static const double moduleRadius = 282;
  static const double moduleLabelLength = 162;

  static const double labelHeight = 28;
  static const double labelBoxWidth = 220;
  static const double _labelGap = 6;

  final _CourseData data;
  final Map<String, double> trackAngle = {};
  Map<String, Offset>? _labelCenters;

  /// Where each track's name pill goes: under its node, or above it when the
  /// spot below would cover another node or an earlier label.
  Map<String, Offset> labelCenters() {
    final cached = _labelCenters;
    if (cached != null) return cached;
    const r = trackNodeRadius;
    const dy = r + _labelGap + labelHeight / 2;
    final nodes = [
      (center, centerRadius),
      for (final id in data.trackIds) (trackPos(id), r),
    ];
    final placed = <Rect>[];
    final result = <String, Offset>{};
    for (final id in data.trackIds) {
      final pos = trackPos(id);
      // Rough text width: enough to test for overlaps, not to lay out text.
      final width = data.labelOf(id).length * 10.0 + 24;
      Rect rectAt(Offset c) =>
          Rect.fromCenter(center: c, width: width, height: labelHeight);
      bool clear(Rect rect) =>
          placed.every((p) => !p.overlaps(rect)) &&
          nodes.every((n) => n.$1 == pos || !_circleHits(n.$1, n.$2, rect));
      final below = pos + const Offset(0, dy);
      final above = pos - const Offset(0, dy);
      final choice =
          clear(rectAt(below))
              ? below
              : clear(rectAt(above))
              ? above
              : below;
      result[id] = choice;
      placed.add(rectAt(choice));
    }
    return _labelCenters = result;
  }

  static bool _circleHits(Offset c, double radius, Rect rect) {
    final nearest = Offset(
      c.dx.clamp(rect.left, rect.right),
      c.dy.clamp(rect.top, rect.bottom),
    );
    return (nearest - c).distance < radius;
  }

  final Map<String, List<double>> moduleAngles = {};

  static Offset polar(double radius, double angle) =>
      center + Offset(math.cos(angle) * radius, math.sin(angle) * radius);

  Offset trackPos(String id) => polar(trackRadius, trackAngle[id] ?? 0);

  /// Which track (and module index) a tap on a module label hits.
  (String, int)? moduleAt(Offset p) {
    final d = p - center;
    final r = d.distance;
    if (r < moduleRadius - 24 || r > moduleRadius + moduleLabelLength + 10) {
      return null;
    }
    final a = math.atan2(d.dy, d.dx);
    (String, int)? best;
    var bestDelta = double.infinity;
    moduleAngles.forEach((track, angles) {
      for (var i = 0; i < angles.length; i++) {
        var delta = (a - angles[i]).abs() % (2 * math.pi);
        if (delta > math.pi) delta = 2 * math.pi - delta;
        if (delta < bestDelta) {
          bestDelta = delta;
          best = (track, i);
        }
      }
    });
    return bestDelta < 0.09 ? best : null;
  }
}

class _OverviewMap extends StatefulWidget {
  const _OverviewMap({
    super.key,
    required this.data,
    required this.onOpenTrack,
  });

  final _CourseData data;
  final ValueChanged<String> onOpenTrack;

  @override
  State<_OverviewMap> createState() => _OverviewMapState();
}

class _OverviewMapState extends State<_OverviewMap>
    with SingleTickerProviderStateMixin {
  final _controller = TransformationController();
  late final AnimationController _pulse;
  late _RadialLayout _layout;
  Size? _viewport;

  @override
  void initState() {
    super.initState();
    _layout = _RadialLayout(widget.data);
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();
  }

  @override
  void didUpdateWidget(covariant _OverviewMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.data != widget.data) _layout = _RadialLayout(widget.data);
  }

  @override
  void dispose() {
    _controller.dispose();
    _pulse.dispose();
    super.dispose();
  }

  void _fit(Size viewport) {
    final scale =
        math.min(viewport.width, viewport.height) / _RadialLayout.size * 0.98;
    final dx = (viewport.width - _RadialLayout.size * scale) / 2;
    final dy = (viewport.height - _RadialLayout.size * scale) / 2;
    _controller.value =
        Matrix4.identity()
          ..translateByDouble(dx, dy, 0, 1)
          ..scaleByDouble(scale, scale, 1, 1);
  }

  @override
  Widget build(BuildContext context) {
    final data = widget.data;
    final next = data.nextTopic();
    final nextTrack = next == null ? null : data.trackOfTopic[next];

    return Stack(
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final viewport = constraints.biggest;
            if (_viewport != viewport) {
              _viewport = viewport;
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted) _fit(viewport);
              });
            }
            final minScale =
                math.min(viewport.width, viewport.height) / _RadialLayout.size;
            return InteractiveViewer(
              transformationController: _controller,
              constrained: false,
              minScale: minScale * 0.8,
              maxScale: 3.5,
              boundaryMargin: const EdgeInsets.all(400),
              child: SizedBox(
                width: _RadialLayout.size,
                height: _RadialLayout.size,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned.fill(
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTapUp: (details) {
                          final hit = _layout.moduleAt(details.localPosition);
                          if (hit != null) widget.onOpenTrack(hit.$1);
                        },
                        child: AnimatedBuilder(
                          animation: _pulse,
                          builder:
                              (context, _) => CustomPaint(
                                painter: _OverviewPainter(
                                  layout: _layout,
                                  data: data,
                                  pulse: _pulse.value,
                                  highlightTrack: nextTrack,
                                ),
                              ),
                        ),
                      ),
                    ),
                    _positionedAt(
                      _RadialLayout.center,
                      _RadialLayout.centerRadius,
                      _CenterNode(
                        title: data.map.title,
                        progress: data.progressOf(data.trackOfTopic.keys),
                      ),
                    ),
                    for (final id in data.trackIds)
                      _positionedAt(
                        _layout.trackPos(id),
                        _RadialLayout.trackNodeRadius,
                        _TrackNode(
                          icon: data.iconOf(id),
                          color: data.colorOf(id),
                          progress: data.progressOf(data.topicsOfTrack(id)),
                          highlighted: id == nextTrack,
                          onTap: () => widget.onOpenTrack(id),
                        ),
                      ),
                    // Labels go last so no node is painted over them.
                    for (final entry in _layout.labelCenters().entries)
                      Positioned(
                        left: entry.value.dx - _RadialLayout.labelBoxWidth / 2,
                        top: entry.value.dy - _RadialLayout.labelHeight / 2,
                        width: _RadialLayout.labelBoxWidth,
                        height: _RadialLayout.labelHeight,
                        child: Center(
                          child: _TrackLabel(
                            title: data.labelOf(entry.key),
                            color: data.colorOf(entry.key),
                            onTap: () => widget.onOpenTrack(entry.key),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        ),
        Positioned(
          left: 16,
          right: 16,
          bottom: 12,
          child: _OverviewFooter(
            data: data,
            nextTopic: next,
            onFit: () {
              final v = _viewport;
              if (v != null) _fit(v);
            },
            onOpenTrack: widget.onOpenTrack,
          ),
        ),
      ],
    );
  }

  Widget _positionedAt(Offset center, double radius, Widget child) {
    return Positioned(
      left: center.dx - radius,
      top: center.dy - radius,
      width: radius * 2,
      height: radius * 2,
      child: child,
    );
  }
}

class _CenterNode extends StatelessWidget {
  const _CenterNode({required this.title, required this.progress});

  final String title;
  final double progress;

  @override
  Widget build(BuildContext context) {
    const r = _RadialLayout.centerRadius;
    return Center(
      child: Container(
        width: r * 2,
        height: r * 2,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const RadialGradient(
            colors: [GlowColors.mossLight, GlowColors.moss],
          ),
          border: Border.all(color: GlowColors.glow, width: 3),
          boxShadow: [
            BoxShadow(
              color: GlowColors.glow.withValues(alpha: 0.35),
              blurRadius: 40,
            ),
          ],
        ),
        padding: const EdgeInsets.all(14),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.school_rounded, color: GlowColors.glow, size: 34),
            const SizedBox(height: 4),
            Text(
              title,
              textAlign: TextAlign.center,
              maxLines: 2,
              style: GlowText.title(size: 17),
            ),
            const SizedBox(height: 2),
            Text(
              '${(progress * 100).round()}% done',
              style: GlowText.label(size: 12, color: GlowColors.glow),
            ),
          ],
        ),
      ),
    );
  }
}

class _TrackNode extends StatelessWidget {
  const _TrackNode({
    required this.icon,
    required this.color,
    required this.progress,
    required this.highlighted,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final double progress;
  final bool highlighted;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    const r = _RadialLayout.trackNodeRadius;
    return Pressable(
      onTap: onTap,
      child: Container(
        width: r * 2,
        height: r * 2,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: GlowColors.forest,
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: highlighted ? 0.6 : 0.3),
              blurRadius: highlighted ? 30 : 18,
            ),
          ],
        ),
        child: GlowRing(
          value: progress,
          color: color,
          size: r * 2,
          stroke: 6,
          child: Icon(icon, color: color, size: 32),
        ),
      ),
    );
  }
}

class _TrackLabel extends StatelessWidget {
  const _TrackLabel({
    required this.title,
    required this.color,
    required this.onTap,
  });

  final String title;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(
          color: GlowColors.forest.withValues(alpha: 0.92),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withValues(alpha: 0.35)),
        ),
        child: Text(
          title,
          textAlign: TextAlign.center,
          maxLines: 1,
          softWrap: false,
          style: GlowText.title(size: 17, color: color),
        ),
      ),
    );
  }
}

class _OverviewPainter extends CustomPainter {
  _OverviewPainter({
    required this.layout,
    required this.data,
    required this.pulse,
    required this.highlightTrack,
  });

  final _RadialLayout layout;
  final _CourseData data;
  final double pulse;
  final String? highlightTrack;

  @override
  void paint(Canvas canvas, Size size) {
    const c = _RadialLayout.center;

    // Soft orbit rings.
    final orbit =
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..color = GlowColors.mist.withValues(alpha: 0.06);
    canvas.drawCircle(c, _RadialLayout.trackRadius, orbit);
    canvas.drawCircle(c, _RadialLayout.moduleRadius, orbit);

    // Bridges between branches, drawn first so they sit underneath.
    final pairs = <String, int>{};
    for (final b in data.map.connections) {
      final a = data.trackOfTopic[b.from];
      final z = data.trackOfTopic[b.to];
      if (a == null || z == null || a == z) continue;
      final key = a.compareTo(z) < 0 ? '$a|$z' : '$z|$a';
      pairs[key] = (pairs[key] ?? 0) + 1;
    }
    pairs.forEach((key, count) {
      final ids = key.split('|');
      final p1 = layout.trackPos(ids[0]);
      final p2 = layout.trackPos(ids[1]);
      final mid = Offset.lerp(p1, p2, 0.5)!;
      final control = Offset.lerp(mid, c, 0.55)!;
      final path =
          Path()
            ..moveTo(p1.dx, p1.dy)
            ..quadraticBezierTo(control.dx, control.dy, p2.dx, p2.dy);
      final paint =
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.2 + count * 0.8
            ..shader = LinearGradient(
              colors: [
                data.colorOf(ids[0]).withValues(alpha: 0.28),
                data.colorOf(ids[1]).withValues(alpha: 0.28),
              ],
            ).createShader(Rect.fromPoints(p1, p2));
      _drawDashed(canvas, path, paint, dash: 7, gap: 6);
    });

    for (final id in data.trackIds) {
      final color = data.colorOf(id);
      final tp = layout.trackPos(id);
      final angle = layout.trackAngle[id] ?? 0;
      final highlighted = id == highlightTrack;

      // Trunk: centre → branch.
      final trunk =
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeCap = StrokeCap.round
            ..strokeWidth = highlighted ? 9 : 7
            ..color = color.withValues(alpha: highlighted ? 0.85 : 0.55);
      final start = _RadialLayout.polar(_RadialLayout.centerRadius - 4, angle);
      final ctrl = _RadialLayout.polar(
        (_RadialLayout.centerRadius + _RadialLayout.trackRadius) / 2,
        angle + 0.18,
      );
      canvas.drawPath(
        Path()
          ..moveTo(start.dx, start.dy)
          ..quadraticBezierTo(ctrl.dx, ctrl.dy, tp.dx, tp.dy),
        trunk,
      );

      if (highlighted) {
        // A spark travelling along the trunk towards the next lesson.
        final t = pulse;
        final p = Offset(
          (1 - t) * (1 - t) * start.dx +
              2 * (1 - t) * t * ctrl.dx +
              t * t * tp.dx,
          (1 - t) * (1 - t) * start.dy +
              2 * (1 - t) * t * ctrl.dy +
              t * t * tp.dy,
        );
        canvas.drawCircle(
          p,
          7,
          Paint()
            ..color = GlowColors.mist
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
        );
      }

      // Twigs: branch → modules, with radial labels.
      final modules = data.map.tracks[id]?.modules ?? const <MapModule>[];
      final angles = layout.moduleAngles[id] ?? const <double>[];
      for (var i = 0; i < modules.length && i < angles.length; i++) {
        final a = angles[i];
        final end = _RadialLayout.polar(_RadialLayout.moduleRadius - 12, a);
        final twigCtrl = _RadialLayout.polar(
          (_RadialLayout.trackRadius + _RadialLayout.moduleRadius) / 2,
          (angle + a) / 2,
        );
        final progress = data.progressOf(modules[i].topicIds);
        canvas.drawPath(
          Path()
            ..moveTo(tp.dx, tp.dy)
            ..quadraticBezierTo(twigCtrl.dx, twigCtrl.dy, end.dx, end.dy),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeCap = StrokeCap.round
            ..strokeWidth = 3
            ..color = color.withValues(alpha: 0.45),
        );
        // Module dot: filled when the whole module is done.
        canvas.drawCircle(end, 7, Paint()..color = GlowColors.forest);
        canvas.drawCircle(
          end,
          7,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.5
            ..color = color,
        );
        if (progress > 0) {
          canvas.drawArc(
            Rect.fromCircle(center: end, radius: 7),
            -math.pi / 2,
            2 * math.pi * progress,
            true,
            Paint()..color = color,
          );
        }
        _drawRadialLabel(
          canvas,
          modules[i].title,
          a,
          color: Color.lerp(
            GlowColors.mist,
            color,
            0.35,
          )!.withValues(alpha: progress >= 1 ? 0.6 : 1),
          done: progress >= 1,
        );
      }
    }
  }

  void _drawRadialLabel(
    Canvas canvas,
    String text,
    double angle, {
    required Color color,
    required bool done,
  }) {
    final painter = TextPainter(
      text: TextSpan(
        text: done ? '$text ✓' : text,
        style: GlowText.body(size: 18, weight: FontWeight.w700, color: color),
      ),
      textDirection: TextDirection.ltr,
      maxLines: 1,
      ellipsis: '…',
    )..layout(maxWidth: _RadialLayout.moduleLabelLength);

    // Keep text upright: labels on the left half read from the outside in.
    final normalized = (angle + math.pi * 2) % (math.pi * 2);
    final leftSide = normalized > math.pi / 2 && normalized < math.pi * 1.5;
    final anchor = _RadialLayout.polar(_RadialLayout.moduleRadius + 4, angle);

    canvas.save();
    canvas.translate(anchor.dx, anchor.dy);
    if (leftSide) {
      canvas.rotate(angle + math.pi);
      painter.paint(canvas, Offset(-painter.width, -painter.height / 2));
    } else {
      canvas.rotate(angle);
      painter.paint(canvas, Offset(0, -painter.height / 2));
    }
    canvas.restore();
  }

  void _drawDashed(
    Canvas canvas,
    Path path,
    Paint paint, {
    required double dash,
    required double gap,
  }) {
    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final end = math.min(distance + dash, metric.length);
        canvas.drawPath(metric.extractPath(distance, end), paint);
        distance = end + gap;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _OverviewPainter old) =>
      old.pulse != pulse ||
      old.highlightTrack != highlightTrack ||
      old.data != data;
}

class _OverviewFooter extends StatelessWidget {
  const _OverviewFooter({
    required this.data,
    required this.nextTopic,
    required this.onFit,
    required this.onOpenTrack,
  });

  final _CourseData data;
  final String? nextTopic;
  final VoidCallback onFit;
  final ValueChanged<String> onOpenTrack;

  @override
  Widget build(BuildContext context) {
    final next = nextTopic;
    final trackId = next == null ? null : data.trackOfTopic[next];
    final color = trackId == null ? GlowColors.glow : data.colorOf(trackId);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: GlassCard(
            accent: color,
            padding: const EdgeInsets.fromLTRB(14, 10, 10, 10),
            radius: 18,
            onTap: trackId == null ? null : () => onOpenTrack(trackId),
            child: Row(
              children: [
                Icon(Icons.flag_rounded, color: color, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        next == null ? 'COURSE COMPLETE' : 'YOU ARE HERE',
                        style: GlowText.label(size: 10, color: color),
                      ),
                      Text(
                        next == null
                            ? 'Every branch explored!'
                            : '${data.labelOf(trackId!)} · ${data.titleOf(next)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GlowText.body(size: 13.5),
                      ),
                      Text(
                        'Pinch to zoom · tap a branch',
                        style: GlowText.caption(size: 11),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.chevron_right_rounded,
                  color: GlowColors.mistMuted,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 10),
        GlowIconButton(
          icon: Icons.center_focus_strong_rounded,
          tooltip: 'Fit map',
          onPressed: onFit,
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Tab 2: the route through the stages
// ---------------------------------------------------------------------------

class _RouteView extends StatelessWidget {
  const _RouteView({
    super.key,
    required this.data,
    required this.onOpenTrack,
    required this.onOpenTopic,
  });

  final _CourseData data;
  final ValueChanged<String> onOpenTrack;
  final ValueChanged<String> onOpenTopic;

  @override
  Widget build(BuildContext context) {
    final current = data.currentStageIndex();
    final next = data.nextTopic();
    final stages = data.map.stages;
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
      itemCount: stages.length,
      itemBuilder: (context, i) {
        final stage = stages[i];
        final topicIds = stage.trackIds.expand(data.topicsOfTrack).toList();
        final progress = data.progressOf(topicIds);
        final state =
            progress >= 1
                ? _StageState.done
                : i == current
                ? _StageState.current
                : i < current
                ? _StageState.open
                : _StageState.ahead;
        final color = data.colorOf(stage.trackIds.first);
        final nextHere = next != null && topicIds.contains(next) ? next : null;
        return EntranceAnimation(
          index: i,
          child: _StageTile(
            number: i + 1,
            isLast: i == stages.length - 1,
            stage: stage,
            state: state,
            color: color,
            progress: progress,
            data: data,
            nextTopic: nextHere,
            onOpenTrack: onOpenTrack,
            onOpenTopic: onOpenTopic,
          ),
        );
      },
    );
  }
}

enum _StageState { done, current, open, ahead }

class _StageTile extends StatelessWidget {
  const _StageTile({
    required this.number,
    required this.isLast,
    required this.stage,
    required this.state,
    required this.color,
    required this.progress,
    required this.data,
    required this.nextTopic,
    required this.onOpenTrack,
    required this.onOpenTopic,
  });

  final int number;
  final bool isLast;
  final MapStage stage;
  final _StageState state;
  final Color color;
  final double progress;
  final _CourseData data;
  final String? nextTopic;
  final ValueChanged<String> onOpenTrack;
  final ValueChanged<String> onOpenTopic;

  @override
  Widget build(BuildContext context) {
    final current = state == _StageState.current;
    final done = state == _StageState.done;
    final dim = state == _StageState.ahead;
    return _RailRow(
      children: [
        SizedBox(
          width: 48,
          child: Column(
            children: [
              Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: done || current ? color : GlowColors.moss,
                  border: Border.all(
                    color: color.withValues(alpha: dim ? 0.35 : 1),
                    width: 2,
                  ),
                  boxShadow:
                      current
                          ? [
                            BoxShadow(
                              color: color.withValues(alpha: 0.55),
                              blurRadius: 18,
                            ),
                          ]
                          : null,
                ),
                child:
                    done
                        ? const Icon(
                          Icons.check_rounded,
                          color: GlowColors.deepNight,
                        )
                        : Text(
                          '$number',
                          style: GlowText.number(
                            size: 18,
                            color:
                                current
                                    ? GlowColors.deepNight
                                    : GlowColors.mist,
                          ),
                        ),
              ),
              if (!isLast)
                Expanded(
                  child: CustomPaint(
                    size: const Size(4, double.infinity),
                    painter: _DashedLinePainter(
                      color: color.withValues(alpha: done ? 0.8 : 0.35),
                      solid: done,
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 18),
            child: Opacity(
              opacity: dim ? 0.75 : 1,
              child: GlassCard(
                accent: color,
                glowing: current,
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'STAGE $number',
                            style: GlowText.label(size: 10, color: color),
                          ),
                        ),
                        if (current)
                          GlowPill(
                            text: 'You are here',
                            color: color,
                            icon: Icons.my_location_rounded,
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(stage.title, style: GlowText.title(size: 19)),
                    const SizedBox(height: 4),
                    Text(stage.goal, style: GlowText.caption(size: 13)),
                    const SizedBox(height: 12),
                    for (final trackId in stage.trackIds)
                      _RouteTrackRow(
                        title: data.trackTitles[trackId] ?? trackId,
                        pro:
                            premiumAccess.isProTrack(trackId) &&
                            !premiumAccess.hasPro,
                        icon: data.iconOf(trackId),
                        color: data.colorOf(trackId),
                        progress: data.progressOf(data.topicsOfTrack(trackId)),
                        count: data.topicsOfTrack(trackId).length,
                        onTap: () => onOpenTrack(trackId),
                      ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Icon(
                          Icons.emoji_events_rounded,
                          size: 16,
                          color: GlowColors.gold.withValues(alpha: 0.9),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            stage.milestone,
                            style: GlowText.caption(
                              size: 12,
                              color: GlowColors.mistMuted,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (nextTopic != null) ...[
                      const SizedBox(height: 12),
                      GlowButton(
                        label: 'Continue: ${data.titleOf(nextTopic!)}',
                        icon: Icons.play_arrow_rounded,
                        color: color,
                        height: 46,
                        onPressed: () => onOpenTopic(nextTopic!),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _RouteTrackRow extends StatelessWidget {
  const _RouteTrackRow({
    required this.title,
    this.pro = false,
    required this.icon,
    required this.color,
    required this.progress,
    required this.count,
    required this.onTap,
  });

  final String title;

  /// Shows a PRO tag: the track needs Pro beyond its free preview.
  final bool pro;
  final IconData icon;
  final Color color;
  final double progress;
  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Row(
          children: [
            IconTile(icon: icon, color: color, size: 34),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GlowText.body(size: 14),
                        ),
                      ),
                      if (pro) ...[
                        const ProBadge(compact: true),
                        const SizedBox(width: 6),
                      ],
                      Text(
                        '${(progress * count).round()}/$count',
                        style: GlowText.caption(size: 12),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  GlowProgressBar(
                    value: progress,
                    color: color,
                    height: 5,
                    showKnob: false,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            const Icon(
              Icons.chevron_right_rounded,
              color: GlowColors.mistMuted,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}

/// A row whose first child is a fixed-width rail (badge, line or twig) that
/// stretches to the full height of the rest of the row.
///
/// Built with a Stack instead of IntrinsicHeight, because some children
/// (such as GlowProgressBar's LayoutBuilder) cannot report intrinsic sizes.
class _RailRow extends StatelessWidget {
  const _RailRow({required this.children});

  /// The first child must be a SizedBox with a width: it becomes the rail.
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final rail = children.first as SizedBox;
    return Stack(
      children: [
        Positioned(left: 0, top: 0, bottom: 0, child: rail),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [SizedBox(width: rail.width), ...children.skip(1)],
        ),
      ],
    );
  }
}

class _DashedLinePainter extends CustomPainter {
  _DashedLinePainter({required this.color, required this.solid});

  final Color color;
  final bool solid;

  @override
  void paint(Canvas canvas, Size size) {
    final paint =
        Paint()
          ..color = color
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round;
    final x = size.width / 2;
    if (solid) {
      canvas.drawLine(Offset(x, 4), Offset(x, size.height - 4), paint);
      return;
    }
    var y = 6.0;
    while (y < size.height - 4) {
      canvas.drawLine(
        Offset(x, y),
        Offset(x, math.min(y + 6, size.height)),
        paint,
      );
      y += 12;
    }
  }

  @override
  bool shouldRepaint(covariant _DashedLinePainter old) =>
      old.color != color || old.solid != solid;
}

// ---------------------------------------------------------------------------
// Tab 3: bridges between branches
// ---------------------------------------------------------------------------

class _BridgesView extends StatelessWidget {
  const _BridgesView({
    super.key,
    required this.data,
    required this.onOpenTopic,
  });

  final _CourseData data;
  final ValueChanged<String> onOpenTopic;

  @override
  Widget build(BuildContext context) {
    // Group by the pair of branches they connect, in route order.
    final groups = <String, List<TopicBridge>>{};
    for (final b in data.map.connections) {
      final a = data.trackOfTopic[b.from];
      final z = data.trackOfTopic[b.to];
      if (a == null || z == null) continue;
      groups.putIfAbsent('$a|$z', () => []).add(b);
    }
    final keys =
        groups.keys.toList()..sort((x, y) {
          final xa = x.split('|'), ya = y.split('|');
          final c = data.trackIds
              .indexOf(xa[0])
              .compareTo(data.trackIds.indexOf(ya[0]));
          return c != 0
              ? c
              : data.trackIds
                  .indexOf(xa[1])
                  .compareTo(data.trackIds.indexOf(ya[1]));
        });

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 14),
          child: Text(
            'Ideas you learn in one branch come back in another. '
            'Follow a bridge to see where a concept is used next.',
            style: GlowText.caption(size: 13),
          ),
        ),
        for (var g = 0; g < keys.length; g++)
          EntranceAnimation(
            index: g,
            child: _BridgeGroup(
              data: data,
              fromTrack: keys[g].split('|')[0],
              toTrack: keys[g].split('|')[1],
              bridges: groups[keys[g]]!,
              onOpenTopic: onOpenTopic,
            ),
          ),
      ],
    );
  }
}

class _BridgeGroup extends StatelessWidget {
  const _BridgeGroup({
    required this.data,
    required this.fromTrack,
    required this.toTrack,
    required this.bridges,
    required this.onOpenTopic,
  });

  final _CourseData data;
  final String fromTrack;
  final String toTrack;
  final List<TopicBridge> bridges;
  final ValueChanged<String> onOpenTopic;

  @override
  Widget build(BuildContext context) {
    final c1 = data.colorOf(fromTrack);
    final c2 = data.colorOf(toTrack);
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: GlassCard(
        accent: c1,
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(data.iconOf(fromTrack), color: c1, size: 18),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    data.labelOf(fromTrack),
                    overflow: TextOverflow.ellipsis,
                    style: GlowText.label(size: 11, color: c1),
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 6),
                  child: Icon(
                    Icons.arrow_forward_rounded,
                    color: GlowColors.mistMuted,
                    size: 16,
                  ),
                ),
                Icon(data.iconOf(toTrack), color: c2, size: 18),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    data.labelOf(toTrack),
                    overflow: TextOverflow.ellipsis,
                    style: GlowText.label(size: 11, color: c2),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            for (final b in bridges)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        _TopicChip(
                          title: data.titleOf(b.from),
                          color: c1,
                          done: data.isDone(b.from),
                          onTap: () => onOpenTopic(b.from),
                        ),
                        const Icon(
                          Icons.east_rounded,
                          size: 16,
                          color: GlowColors.mistFaint,
                        ),
                        _TopicChip(
                          title: data.titleOf(b.to),
                          color: c2,
                          done: data.isDone(b.to),
                          onTap: () => onOpenTopic(b.to),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      b.label,
                      style: GlowText.caption(
                        size: 12.5,
                        color: GlowColors.mist,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _TopicChip extends StatelessWidget {
  const _TopicChip({
    required this.title,
    required this.color,
    required this.done,
    required this.onTap,
  });

  final String title;
  final Color color;
  final bool done;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: color.withValues(alpha: done ? 0.22 : 0.1),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withValues(alpha: 0.55)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (done) ...[
              Icon(Icons.check_circle_rounded, size: 14, color: color),
              const SizedBox(width: 4),
            ],
            Flexible(
              child: Text(
                title,
                style: GlowText.body(size: 12.5),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// One branch as a tree mind map
// ---------------------------------------------------------------------------

class _TrackMapPage extends StatefulWidget {
  const _TrackMapPage({
    required this.data,
    required this.trackId,
    required this.onOpenTopic,
  });

  final _CourseData data;
  final String trackId;
  final Future<void> Function(String topicId) onOpenTopic;

  @override
  State<_TrackMapPage> createState() => _TrackMapPageState();
}

class _TrackMapPageState extends State<_TrackMapPage> {
  Future<void> _open(String topicId) async {
    await widget.onOpenTopic(topicId);
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final data = widget.data;
    final id = widget.trackId;
    final track = data.map.tracks[id];
    final color = data.colorOf(id);
    final topics = data.topicsOfTrack(id);
    final progress = data.progressOf(topics);
    final next = topics.firstWhere(
      (t) => !data.isDone(t) && !data.isLocked(t),
      orElse: () => '',
    );

    return Scaffold(
      body: GlowBackground(
        accent: color,
        child: SafeArea(
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: _MapHeader(
                  title: data.trackTitles[id] ?? id,
                  subtitle:
                      '${topics.where(data.isDone).length} of ${topics.length} lessons · ${track?.modules.length ?? 0} modules',
                  onBack: () => Navigator.of(context).pop(),
                  accent: color,
                  icon: data.iconOf(id),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 18),
                  child: _TrackHero(
                    color: color,
                    icon: data.iconOf(id),
                    progress: progress,
                    hookSteps: track?.hookSteps ?? const [],
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
                sliver: SliverList.builder(
                  itemCount: track?.modules.length ?? 0,
                  itemBuilder:
                      (context, i) => EntranceAnimation(
                        index: i,
                        child: _ModuleBranch(
                          index: i,
                          isLast: i == track!.modules.length - 1,
                          module: track.modules[i],
                          color: color,
                          data: data,
                          nextTopic: next,
                          currentTrack: id,
                          onOpenTopic: _open,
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
}

class _TrackHero extends StatelessWidget {
  const _TrackHero({
    required this.color,
    required this.icon,
    required this.progress,
    required this.hookSteps,
  });

  final Color color;
  final IconData icon;
  final double progress;
  final List<String> hookSteps;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      accent: color,
      glowing: true,
      child: Row(
        children: [
          GlowRing(
            value: progress,
            color: color,
            size: 72,
            stroke: 6,
            child: Text(
              '${(progress * 100).round()}%',
              style: GlowText.number(size: 17),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.psychology_rounded, color: color, size: 16),
                    const SizedBox(width: 6),
                    Text(
                      'MEMORY HOOK',
                      style: GlowText.label(size: 10, color: color),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 4,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    for (var i = 0; i < hookSteps.length; i++) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          hookSteps[i],
                          style: GlowText.body(
                            size: 12,
                            weight: FontWeight.w700,
                          ),
                        ),
                      ),
                      if (i < hookSteps.length - 1)
                        Icon(
                          Icons.arrow_right_alt_rounded,
                          size: 16,
                          color: color.withValues(alpha: 0.8),
                        ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ModuleBranch extends StatelessWidget {
  const _ModuleBranch({
    required this.index,
    required this.isLast,
    required this.module,
    required this.color,
    required this.data,
    required this.nextTopic,
    required this.currentTrack,
    required this.onOpenTopic,
  });

  final int index;
  final bool isLast;
  final MapModule module;
  final Color color;
  final _CourseData data;
  final String nextTopic;
  final String currentTrack;
  final Future<void> Function(String topicId) onOpenTopic;

  @override
  Widget build(BuildContext context) {
    final progress = data.progressOf(module.topicIds);
    final done = progress >= 1;
    return _RailRow(
      children: [
        // The trunk of the tree, running through every module.
        SizedBox(
          width: 40,
          child: Column(
            children: [
              Container(
                width: 36,
                height: 36,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: done ? color : GlowColors.moss,
                  border: Border.all(color: color, width: 2),
                ),
                child:
                    done
                        ? const Icon(
                          Icons.check_rounded,
                          size: 20,
                          color: GlowColors.deepNight,
                        )
                        : Text(
                          '${index + 1}',
                          style: GlowText.number(size: 15),
                        ),
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 3,
                    margin: const EdgeInsets.symmetric(vertical: 2),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(2),
                      color: color.withValues(alpha: 0.4),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        module.title,
                        style: GlowText.title(size: 18),
                      ),
                    ),
                    GlowPill(
                      text:
                          '${module.topicIds.where(data.isDone).length}/${module.topicIds.length}',
                      color: color,
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(module.summary, style: GlowText.caption(size: 12.5)),
                const SizedBox(height: 10),
                for (var i = 0; i < module.topicIds.length; i++)
                  _LeafRow(
                    topicId: module.topicIds[i],
                    isLast: i == module.topicIds.length - 1,
                    color: color,
                    data: data,
                    isNext: module.topicIds[i] == nextTopic,
                    currentTrack: currentTrack,
                    onOpenTopic: onOpenTopic,
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _LeafRow extends StatelessWidget {
  const _LeafRow({
    required this.topicId,
    required this.isLast,
    required this.color,
    required this.data,
    required this.isNext,
    required this.currentTrack,
    required this.onOpenTopic,
  });

  final String topicId;
  final bool isLast;
  final Color color;
  final _CourseData data;
  final bool isNext;
  final String currentTrack;
  final Future<void> Function(String topicId) onOpenTopic;

  @override
  Widget build(BuildContext context) {
    final done = data.isDone(topicId);
    final locked = data.isLocked(topicId);
    final minutes = data.topics[topicId]?.estimatedMinutes ?? 0;
    final bridges =
        data.map.bridgesFor(topicId).where((b) {
          final other = b.from == topicId ? b.to : b.from;
          return data.trackOfTopic[other] != currentTrack;
        }).toList();

    final proLocked = premiumAccess.isTopicLocked(topicId: topicId);
    final IconData statusIcon;
    final Color statusColor;
    if (done) {
      statusIcon = Icons.check_circle_rounded;
      statusColor = color;
    } else if (proLocked) {
      statusIcon = Icons.workspace_premium_rounded;
      statusColor = GlowColors.gold;
    } else if (isNext) {
      statusIcon = Icons.play_circle_fill_rounded;
      statusColor = GlowColors.gold;
    } else if (locked) {
      statusIcon = Icons.lock_rounded;
      statusColor = GlowColors.mistFaint;
    } else {
      statusIcon = Icons.radio_button_unchecked_rounded;
      statusColor = GlowColors.mistMuted;
    }

    return _RailRow(
      children: [
        // Twig from the module's spine to this leaf.
        SizedBox(
          width: 18,
          child: CustomPaint(
            painter: _TwigPainter(
              color: color.withValues(alpha: 0.45),
              isLast: isLast,
            ),
          ),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Pressable(
              onTap: () => onOpenTopic(topicId),
              child: Container(
                padding: const EdgeInsets.fromLTRB(10, 9, 10, 9),
                decoration: BoxDecoration(
                  color:
                      isNext
                          ? GlowColors.gold.withValues(alpha: 0.1)
                          : GlowColors.moss.withValues(
                            alpha: done ? 0.45 : 0.7,
                          ),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color:
                        isNext
                            ? GlowColors.gold.withValues(alpha: 0.7)
                            : GlowColors.border,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(statusIcon, size: 20, color: statusColor),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            data.titleOf(topicId),
                            style: GlowText.body(
                              size: 14.5,
                              color:
                                  locked
                                      ? GlowColors.mistMuted
                                      : GlowColors.mist,
                            ),
                          ),
                        ),
                        if (proLocked)
                          const Padding(
                            padding: EdgeInsets.only(right: 6),
                            child: ProBadge(compact: true),
                          ),
                        if (isNext)
                          Padding(
                            padding: const EdgeInsets.only(right: 6),
                            child: Text(
                              'NEXT',
                              style: GlowText.label(
                                size: 10,
                                color: GlowColors.gold,
                              ),
                            ),
                          ),
                        if (minutes > 0)
                          Text(
                            '$minutes min',
                            style: GlowText.caption(size: 11.5),
                          ),
                      ],
                    ),
                    if (bridges.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          for (final b in bridges)
                            _BridgeTag(
                              data: data,
                              otherTopic: b.from == topicId ? b.to : b.from,
                              outgoing: b.from == topicId,
                              onTap: onOpenTopic,
                            ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _BridgeTag extends StatelessWidget {
  const _BridgeTag({
    required this.data,
    required this.otherTopic,
    required this.outgoing,
    required this.onTap,
  });

  final _CourseData data;
  final String otherTopic;
  final bool outgoing;
  final Future<void> Function(String topicId) onTap;

  @override
  Widget build(BuildContext context) {
    final track = data.trackOfTopic[otherTopic];
    final color = track == null ? GlowColors.glow : data.colorOf(track);
    return Pressable(
      onTap: () => onTap(otherTopic),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withValues(alpha: 0.4)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              outgoing ? Icons.call_made_rounded : Icons.call_received_rounded,
              size: 13,
              color: color,
            ),
            const SizedBox(width: 4),
            Text(
              data.titleOf(otherTopic),
              style: GlowText.body(size: 11.5, color: color),
            ),
          ],
        ),
      ),
    );
  }
}

class _TwigPainter extends CustomPainter {
  _TwigPainter({required this.color, required this.isLast});

  final Color color;
  final bool isLast;

  @override
  void paint(Canvas canvas, Size size) {
    final paint =
        Paint()
          ..color = color
          ..strokeWidth = 2
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round;
    const x = 4.0;
    const y = 19.0; // middle of the leaf's first line
    // Vertical spine down to this leaf (and beyond, unless it is the last).
    canvas.drawLine(
      const Offset(x, 0),
      Offset(x, isLast ? y : size.height),
      paint,
    );
    // Curve into the leaf.
    final path =
        Path()
          ..moveTo(x, y - 6)
          ..quadraticBezierTo(x, y, x + 8, y)
          ..lineTo(size.width, y);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _TwigPainter old) =>
      old.color != color || old.isLast != isLast;
}

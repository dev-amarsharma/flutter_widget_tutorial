import 'dart:convert';

import 'package:flutter/services.dart';

/// The course mind map: learning stages (the route), the modules inside each
/// track, and the bridges between topics of different tracks.
///
/// Loaded from `assets/curriculum_map.json`. Topic and track ids match
/// `assets/topics_manifest.json`.
class CurriculumMap {
  final String title;
  final String subtitle;
  final List<MapStage> stages;
  final Map<String, TrackMap> tracks;
  final List<TopicBridge> connections;

  const CurriculumMap({
    required this.title,
    required this.subtitle,
    required this.stages,
    required this.tracks,
    required this.connections,
  });

  static const String assetPath = 'assets/curriculum_map.json';
  static CurriculumMap? _cached;

  static Future<CurriculumMap> load() async {
    final cached = _cached;
    if (cached != null) return cached;
    final raw = await rootBundle.loadString(assetPath);
    return _cached =
        CurriculumMap.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  factory CurriculumMap.fromJson(Map<String, dynamic> json) {
    final tracks = <String, TrackMap>{};
    (json['tracks'] as Map<String, dynamic>? ?? const {}).forEach((id, value) {
      tracks[id] = TrackMap.fromJson(id, value as Map<String, dynamic>);
    });
    return CurriculumMap(
      title: json['title'] as String? ?? 'Course map',
      subtitle: json['subtitle'] as String? ?? '',
      stages: (json['stages'] as List<dynamic>? ?? const [])
          .map((s) => MapStage.fromJson(s as Map<String, dynamic>))
          .toList(),
      tracks: tracks,
      connections: (json['connections'] as List<dynamic>? ?? const [])
          .map((c) => TopicBridge.fromJson(c as Map<String, dynamic>))
          .toList(),
    );
  }

  /// Bridges that start or end at [topicId].
  List<TopicBridge> bridgesFor(String topicId) => connections
      .where((c) => c.from == topicId || c.to == topicId)
      .toList();
}

class MapStage {
  final String id;
  final String title;
  final List<String> trackIds;
  final String goal;
  final String milestone;

  const MapStage({
    required this.id,
    required this.title,
    required this.trackIds,
    required this.goal,
    required this.milestone,
  });

  factory MapStage.fromJson(Map<String, dynamic> json) => MapStage(
        id: json['id'] as String,
        title: json['title'] as String,
        trackIds: List<String>.from(json['trackIds'] as List<dynamic>),
        goal: json['goal'] as String? ?? '',
        milestone: json['milestone'] as String? ?? '',
      );
}

class TrackMap {
  final String trackId;

  /// Short name used where space is tight (map nodes, chips).
  final String label;

  /// Memory hook: the track's story in a few words, joined with arrows.
  final String hook;
  final List<MapModule> modules;

  const TrackMap({
    required this.trackId,
    required this.label,
    required this.hook,
    required this.modules,
  });

  factory TrackMap.fromJson(String id, Map<String, dynamic> json) => TrackMap(
        trackId: id,
        label: json['label'] as String? ?? '',
        hook: json['hook'] as String? ?? '',
        modules: (json['modules'] as List<dynamic>? ?? const [])
            .map((m) => MapModule.fromJson(m as Map<String, dynamic>))
            .toList(),
      );

  List<String> get hookSteps => hook
      .split('→')
      .map((s) => s.trim())
      .where((s) => s.isNotEmpty)
      .toList();
}

class MapModule {
  final String title;
  final String summary;
  final List<String> topicIds;

  const MapModule({
    required this.title,
    required this.summary,
    required this.topicIds,
  });

  factory MapModule.fromJson(Map<String, dynamic> json) => MapModule(
        title: json['title'] as String,
        summary: json['summary'] as String? ?? '',
        topicIds: List<String>.from(json['topicIds'] as List<dynamic>),
      );
}

class TopicBridge {
  final String from;
  final String to;
  final String label;

  const TopicBridge({required this.from, required this.to, required this.label});

  factory TopicBridge.fromJson(Map<String, dynamic> json) => TopicBridge(
        from: json['from'] as String,
        to: json['to'] as String,
        label: json['label'] as String? ?? '',
      );
}

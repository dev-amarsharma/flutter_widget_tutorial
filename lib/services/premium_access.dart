import '../models/app_config.dart';
import '../models/topic_manifest.dart';
import 'app_config_service.dart';
import 'performance_service.dart';
import 'purchase_service.dart';
import 'topics_manifest_repository.dart';

/// Decides which lessons a user can open.
///
/// Two rules apply:
/// * **Pro**, from `premium` in assets/app_config.json: tracks listed in
///   `freeTrackIds` are free; in every other track the first
///   `freePreviewLessonsPerTrack` lessons are a free preview and the rest
///   need Pro.
/// * **Order**: a lesson opens only after its prerequisites (from
///   topics_manifest.json) are finished, for free and Pro users alike.
class PremiumAccess {
  final Map<String, String> _trackOfTopic = {};
  final Map<String, int> _positionInTrack = {};
  final Map<String, String> _topicOfAsset = {};
  final Map<String, String> _assetOfTopic = {};
  final Map<String, List<String>> _prerequisites = {};
  bool _ready = false;

  Future<void> init() async {
    final manifest = await topicsManifestRepository.loadManifest();
    load(manifest);
  }

  /// Builds the lookup tables from [manifest]. Public for tests.
  void load(TopicManifest manifest) {
    _trackOfTopic.clear();
    _positionInTrack.clear();
    _topicOfAsset.clear();
    _assetOfTopic.clear();
    _prerequisites.clear();
    for (final track in manifest.tracks) {
      for (var i = 0; i < track.topicIds.length; i++) {
        _trackOfTopic[track.topicIds[i]] = track.id;
        _positionInTrack[track.topicIds[i]] = i;
      }
    }
    for (final topic in manifest.topics) {
      _topicOfAsset[topic.lessonAsset] = topic.id;
      _assetOfTopic[topic.id] = topic.lessonAsset;
      _prerequisites[topic.id] = topic.prerequisites;
    }
    _ready = true;
  }

  PremiumConfig? get _config {
    try {
      final c = appConfigService.config.premium;
      return c.enabled ? c : null;
    } on StateError {
      return null; // Config not loaded (e.g. in isolated widget tests).
    }
  }

  bool get enabled => _config != null;

  bool get hasPro => purchaseService.isPro.value;

  String? resolveTopicId({String? topicId, String? assetPath}) =>
      topicId ?? (assetPath == null ? null : _topicOfAsset[assetPath]);

  /// Whether [trackId] is a Pro track (regardless of what the user owns).
  bool isProTrack(String trackId) {
    final c = _config;
    return c != null && _ready && !c.freeTrackIds.contains(trackId);
  }

  /// Whether this lesson belongs to Pro (regardless of what the user owns).
  bool isProTopic({String? topicId, String? assetPath}) {
    final c = _config;
    final id = resolveTopicId(topicId: topicId, assetPath: assetPath);
    if (c == null || id == null) return false;
    final track = _trackOfTopic[id];
    if (track == null || !isProTrack(track)) return false;
    return (_positionInTrack[id] ?? 0) >= c.freePreviewLessonsPerTrack;
  }

  /// Whether the user must buy Pro to open this lesson.
  bool isTopicLocked({String? topicId, String? assetPath}) =>
      !hasPro && isProTopic(topicId: topicId, assetPath: assetPath);

  bool _isDone(String topicId) => performanceService.isRead(
        topicId: topicId,
        assetPath: _assetOfTopic[topicId] ?? '',
      );

  /// Prerequisites still to finish before this lesson opens, in manifest
  /// order. Empty when the lesson is open or was already finished.
  List<String> missingPrerequisites({String? topicId, String? assetPath}) {
    final id = resolveTopicId(topicId: topicId, assetPath: assetPath);
    if (id == null) return const [];
    if (performanceService.isRead(
      topicId: id,
      assetPath: assetPath ?? _assetOfTopic[id] ?? '',
    )) {
      return const [];
    }
    return [
      for (final p in _prerequisites[id] ?? const <String>[])
        if (!_isDone(p)) p,
    ];
  }

  /// Whether the lesson can be opened right now: not behind Pro and not
  /// waiting for earlier lessons.
  bool isOpen({String? topicId, String? assetPath}) =>
      !isTopicLocked(topicId: topicId, assetPath: assetPath) &&
      missingPrerequisites(topicId: topicId, assetPath: assetPath).isEmpty;

  bool get isPlaygroundLocked {
    final c = _config;
    return c != null && c.lockCodePlayground && !hasPro;
  }

  /// Number of lessons that need Pro, for the paywall copy.
  int get proLessonCount =>
      _trackOfTopic.keys.where((id) => isProTopic(topicId: id)).length;

  /// Number of tracks that need Pro.
  int get proTrackCount =>
      _trackOfTopic.values.toSet().where(isProTrack).length;

  int get totalTrackCount => _trackOfTopic.values.toSet().length;
}

final premiumAccess = PremiumAccess();

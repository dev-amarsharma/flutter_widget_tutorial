import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

/// Result of an action that earns XP.
class XpGain {
  final int xp;
  final int levelBefore;
  final int levelAfter;

  const XpGain({
    required this.xp,
    required this.levelBefore,
    required this.levelAfter,
  });

  bool get leveledUp => levelAfter > levelBefore;
}

class PerformanceService {
  static const String _readAssetsKey = 'read_assets_list';
  static const String _quizScoresKey = 'quiz_scores_map';
  static const String _xpKey = 'player_xp';
  static const String _streakKey = 'player_streak';
  static const String _bestStreakKey = 'player_best_streak';
  static const String _lastActiveKey = 'player_last_active_day';
  static const String _quizzesPlayedKey = 'player_quizzes_played';

  /// XP for finishing a lesson.
  static const int lessonXp = 20;

  /// XP needed per level.
  static const int xpPerLevel = 100;

  // Singleton
  static final PerformanceService _instance = PerformanceService._internal();
  factory PerformanceService() => _instance;
  PerformanceService._internal();

  Set<String> _readAssets = {};
  Map<String, int> _quizScores = {}; // assetPath -> score (percentage 0-100)
  int _xp = 0;
  int _streak = 0;
  int _bestStreak = 0;
  String? _lastActiveDay;
  int _quizzesPlayed = 0;

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();

    // Load read assets
    final readList = prefs.getStringList(_readAssetsKey);
    if (readList != null) {
      _readAssets = readList.toSet();
    }

    // Load quiz scores
    final scoresJson = prefs.getString(_quizScoresKey);
    if (scoresJson != null) {
      try {
        final decoded = jsonDecode(scoresJson) as Map<String, dynamic>;
        _quizScores = {};
        decoded.forEach((key, value) {
          if (value is int) {
            _quizScores[key] = value;
          }
        });
      } catch (e) {
        // ignore: avoid_print
        print('Error decoding quiz scores: $e');
      }
    }

    _xp = prefs.getInt(_xpKey) ?? 0;
    _streak = prefs.getInt(_streakKey) ?? 0;
    _bestStreak = prefs.getInt(_bestStreakKey) ?? 0;
    _lastActiveDay = prefs.getString(_lastActiveKey);
    _quizzesPlayed = prefs.getInt(_quizzesPlayedKey) ?? 0;

    // Existing users get credit for lessons they already finished.
    if (_xp == 0 && _readAssets.isNotEmpty) {
      _xp = _readAssets.length * lessonXp;
      await prefs.setInt(_xpKey, _xp);
    }
  }

  Set<String> get readAssets => _readAssets;
  Map<String, int> get quizScores => _quizScores;

  // ---- Player stats -------------------------------------------------------

  int get xp => _xp;
  int get level => 1 + _xp ~/ xpPerLevel;
  int get xpIntoLevel => _xp % xpPerLevel;
  double get levelProgress => xpIntoLevel / xpPerLevel;
  int get quizzesPlayed => _quizzesPlayed;
  int get bestStreak => _bestStreak;
  int get lessonsRead => _readAssets.length;

  /// Current daily streak. Shows 0 once a day has been missed.
  int get streak {
    if (_lastActiveDay == null) return 0;
    final today = _dayKey(DateTime.now());
    final yesterday =
        _dayKey(DateTime.now().subtract(const Duration(days: 1)));
    if (_lastActiveDay == today || _lastActiveDay == yesterday) return _streak;
    return 0;
  }

  bool get activeToday => _lastActiveDay == _dayKey(DateTime.now());

  String get rankTitle {
    final l = level;
    if (l >= 20) return 'Flutter Legend';
    if (l >= 12) return 'Widget Wizard';
    if (l >= 7) return 'Layout Ranger';
    if (l >= 3) return 'Sprout Developer';
    return 'Seedling';
  }

  bool isRead({
    String? topicId,
    required String assetPath,
  }) {
    return _readAssets.contains(topicId) || _readAssets.contains(assetPath);
  }

  int? getQuizScore({
    String? topicId,
    required String assetPath,
  }) {
    return _quizScores[topicId] ?? _quizScores[assetPath];
  }

  /// Marks a lesson as read. Returns the XP earned (null if it was already
  /// read). In-memory state updates synchronously so the UI can read the new
  /// level straight away.
  XpGain? markAsRead(
    String assetPath, {
    String? topicId,
  }) {
    final progressKey = topicId ?? assetPath;
    if (_readAssets.contains(progressKey)) return null;
    _readAssets.add(progressKey);
    final gain = _addXp(lessonXp);
    _saveReadAssets();
    return gain;
  }

  /// Awards XP for a finished quiz (the quiz score is already 10 per
  /// correct answer).
  XpGain awardQuizXp(int score) {
    _quizzesPlayed++;
    final gain = _addXp(score);
    SharedPreferences.getInstance()
        .then((p) => p.setInt(_quizzesPlayedKey, _quizzesPlayed));
    return gain;
  }

  XpGain _addXp(int amount) {
    final before = level;
    _xp += amount;
    _touchStreak();
    _savePlayer();
    return XpGain(xp: amount, levelBefore: before, levelAfter: level);
  }

  void _touchStreak() {
    final today = _dayKey(DateTime.now());
    if (_lastActiveDay == today) return;
    final yesterday =
        _dayKey(DateTime.now().subtract(const Duration(days: 1)));
    _streak = _lastActiveDay == yesterday ? _streak + 1 : 1;
    if (_streak > _bestStreak) _bestStreak = _streak;
    _lastActiveDay = today;
  }

  static String _dayKey(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  Future<void> saveQuizScore(
    String assetPath,
    int score,
    int totalQuestions, {
    String? topicId,
  }) async {
    if (totalQuestions <= 0) return;
    // Calculate percentage
    final percentage = (score / totalQuestions * 100).round();
    final progressKey = topicId ?? assetPath;

    // Only update if new score is higher or doesn't exist
    final currentScore = _quizScores[progressKey] ?? _quizScores[assetPath] ?? -1;
    if (percentage > currentScore) {
      _quizScores[progressKey] = percentage;
      await _saveQuizScores();
    }
  }

  Future<void> _saveReadAssets() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_readAssetsKey, _readAssets.toList());
  }

  Future<void> _saveQuizScores() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_quizScoresKey, jsonEncode(_quizScores));
  }

  Future<void> _savePlayer() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_xpKey, _xp);
    await prefs.setInt(_streakKey, _streak);
    await prefs.setInt(_bestStreakKey, _bestStreak);
    if (_lastActiveDay != null) {
      await prefs.setString(_lastActiveKey, _lastActiveDay!);
    }
  }

  Future<void> clearAll() async {
    _readAssets.clear();
    _quizScores.clear();
    _xp = 0;
    _streak = 0;
    _bestStreak = 0;
    _lastActiveDay = null;
    _quizzesPlayed = 0;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_readAssetsKey);
    await prefs.remove(_quizScoresKey);
    await prefs.remove(_xpKey);
    await prefs.remove(_streakKey);
    await prefs.remove(_bestStreakKey);
    await prefs.remove(_lastActiveKey);
    await prefs.remove(_quizzesPlayedKey);
  }
}

final performanceService = PerformanceService();

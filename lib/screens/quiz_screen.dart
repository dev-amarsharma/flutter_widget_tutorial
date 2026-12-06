import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/quiz_question.dart';
import '../services/app_share_service.dart';
import '../services/rewarded_ad_service.dart';
import '../services/interstitial_ad_service.dart';
import '../services/purchase_service.dart';
import '../widgets/banner_ad_widget.dart';
import '../theme/glow_theme.dart';
import '../widgets/custom_dialog.dart';
import '../widgets/glow_widgets.dart';

/// Quiz result data class
class QuizResult {
  final int totalQuestions;
  final int correctAnswers;
  final int wrongAnswers;
  final int remainingLives;
  final int score;

  QuizResult({
    required this.totalQuestions,
    required this.correctAnswers,
    required this.wrongAnswers,
    required this.remainingLives,
    required this.score,
  });
}

/// Main quiz screen widget
/// 
/// Features:
/// - Random selection of up to 40 questions from provided list
/// - Per-question countdown timer (default 30 seconds)
/// - 3 lives system (hearts/stars)
/// - Answer handling with visual feedback
/// - Reward video popup when lives are lost
/// - Result screen on completion
class QuizScreen extends StatefulWidget {
  /// List of quiz questions (can be more than 15)
  final List<QuizQuestion> questions;

  /// Optional: Custom timer duration per question (default: 30 seconds)
  final int timerDurationSeconds;

  /// Whether an ad was shown before starting the quiz
  final bool adShownAtStart;

  /// Base colour of the branch this quiz belongs to.
  final Color accent;

  /// Name shown in the header (branch or topic).
  final String? title;

  const QuizScreen({
    super.key,
    required this.questions,
    this.timerDurationSeconds = 30,
    this.adShownAtStart = false,
    this.accent = GlowColors.glow,
    this.title,
  });

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  // Quiz state
  late List<QuizQuestion> _selectedQuestions;
  int _currentQuestionIndex = 0;
  int _lives = 3;
  int _score = 0;
  int _correctCount = 0;
  int _wrongCount = 0;
  int _combo = 0;
  int _bestCombo = 0;
  
  // Timer state
  Timer? _timer;
  int _timeRemaining = 30;
  bool _isAnswered = false;
  bool _isPaused = false;
  int? _selectedOptionIndex;
  bool _advancing = false;

  @override
  void initState() {
    super.initState();
    _initializeQuiz();
  }

  /// Initialize quiz: randomize and select questions (up to available count)
  void _initializeQuiz() {
    final random = Random();
    final shuffled = List<QuizQuestion>.from(widget.questions)..shuffle(random);
    // Select up to the number of questions available, but prefer 40 if available
    final questionCount = widget.questions.length >= 40 ? 40 : widget.questions.length;
    _selectedQuestions = shuffled.take(questionCount).toList();
    _timeRemaining = widget.timerDurationSeconds;
    _startTimer();
  }

  /// Start the countdown timer for current question
  void _startTimer() {
    _timeRemaining = widget.timerDurationSeconds;
    _isAnswered = false;
    _selectedOptionIndex = null;
    
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted || _isPaused) return;
      
      setState(() {
        if (_timeRemaining > 0) {
          _timeRemaining--;
        } else {
          // Time's up - treat as wrong answer
          _handleTimeout();
        }
      });
    });
  }

  /// Handle timeout: treat as wrong answer
  Future<void> _handleTimeout() async {
    if (_isAnswered) return;
    
    _timer?.cancel();
    _isAnswered = true;
    _wrongCount++;
    _lives--;
    _combo = 0;
    HapticFeedback.heavyImpact();
    
    if (_lives <= 0) {
      await _showLivesLostDialog();
    } else {
      _moveToNextQuestion();
    }
  }

  /// Handle answer selection
  void _handleAnswer(int selectedIndex) {
    if (_isAnswered) return; // Prevent double-taps
    
    _timer?.cancel();
    _isAnswered = true;
    _selectedOptionIndex = selectedIndex;
    
    final question = _selectedQuestions[_currentQuestionIndex];
    final isCorrect = selectedIndex == question.ans;
    
    setState(() {
      if (isCorrect) {
        _correctCount++;
        _combo++;
        if (_combo > _bestCombo) _bestCombo = _combo;
        // +10 points per correct answer, +5 bonus while on a 3+ combo
        _score += 10 + (_combo >= 3 ? 5 : 0);
        HapticFeedback.lightImpact();
      } else {
        _wrongCount++;
        _lives--;
        _combo = 0;
        HapticFeedback.heavyImpact();
      }
    });
    
    // Questions with an explanation wait for the player to read it and tap
    // Continue; the rest move on after a short pause.
    final explain = question.explain;
    if (explain != null && explain.trim().isNotEmpty) return;

    Future.delayed(const Duration(milliseconds: 1500), _advanceAfterAnswer);
  }

  Future<void> _advanceAfterAnswer() async {
    if (!mounted || _advancing) return;
    _advancing = true;
    try {
      if (_lives <= 0) {
        await _showLivesLostDialog();
      } else if (_currentQuestionIndex < _selectedQuestions.length - 1) {
        _moveToNextQuestion();
      } else {
        await _showResultScreen();
      }
    } finally {
      _advancing = false;
    }
  }

  /// Move to next question
  Future<void> _moveToNextQuestion() async {
    if (_currentQuestionIndex < _selectedQuestions.length - 1) {
      setState(() {
        _currentQuestionIndex++;
      });
      _startTimer();
    } else {
      await _showResultScreen();
    }
  }

  /// Show dialog when all lives are lost
  Future<void> _showLivesLostDialog() async {
    _isPaused = true;
    
    // If no ad was shown at the start, show one now before the lives lost
    // dialog. Pro, day-pass and Remove-ads users skip it (and the wait).
    if (!widget.adShownAtStart && !purchaseService.adsRemoved.value) {
      await interstitialAdService.showInterstitialAd(forceLoad: true);
      // Small delay after ad dismissal
      await Future.delayed(const Duration(milliseconds: 300));
    }

    if (!mounted) return;

    final isPro = purchaseService.isPro.value;
    showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: GlowColors.deepNight.withValues(alpha: 0.8),
      builder: (context) => CustomDialog(
        title: 'Out of hearts!',
        message: isPro
            ? 'Pro revive: get one heart back and keep your run going.'
            : 'Watch a short video to get one heart back and keep your run going.',
        icon: Icons.heart_broken_rounded,
        iconColor: GlowColors.pink,
        primaryButtonText: isPro ? 'Revive now' : 'Revive',
        onPrimaryPressed: () {
          Navigator.of(context).pop();
          if (isPro) {
            _revive();
          } else {
            _watchRewardVideo();
          }
        },
        secondaryButtonText: 'Exit',
        onSecondaryPressed: () {
          Navigator.of(context).pop();
          _exitQuiz();
        },
      ),
    );
  }

  /// Grants one heart and continues with the next question.
  void _revive() {
    if (!mounted) return;
    HapticFeedback.mediumImpact();
    setState(() {
      _lives = 1;
      _isPaused = false;
    });
    _moveToNextQuestion();
  }

  /// Watch reward video and grant +1 life
  /// Uses AdMob rewarded ad service
  Future<void> _watchRewardVideo() async {
    if (!mounted) return;
    
    // Check if ad is ready
    if (!rewardedAdService.isAdReady) {
      // Try to load ad first
      await rewardedAdService.loadRewardedAd(
        onAdFailed: (error) {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Content loading failed. Please try after some time.'),
                            duration: Duration(seconds: 3),
            ),
          );
        },
      );
      await Future.delayed(const Duration(seconds: 2));
      
      if (!rewardedAdService.isAdReady) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Content loading failed. Please try after some time.'),
                        duration: Duration(seconds: 3),
          ),
        );
        return;
      }
    }
    
    // Show rewarded ad with callbacks
    final adShown = await rewardedAdService.showRewardedAd(
      onRewardEarned: (reward) => _revive(),
      onAdDismissed: () {
        // Ad was dismissed without reward
        if (!mounted) return;
        if (_lives <= 0) {
          _exitQuiz();
        }
      },
      onAdFailed: (error) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Content loading failed. Please try after some time.'),
                        duration: Duration(seconds: 3),
          ),
        );
        if (_lives <= 0) {
          _exitQuiz();
        }
      },
    );
    
    if (!adShown) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Content loading failed. Please try after some time.'),
                    duration: Duration(seconds: 3),
        ),
      );
    }
  }

  /// Exit quiz and return result
  Future<void> _exitQuiz() async {
    _timer?.cancel();
    
    if (!mounted) return;
    
    final result = QuizResult(
      totalQuestions: _selectedQuestions.length,
      correctAnswers: _correctCount,
      wrongAnswers: _wrongCount,
      remainingLives: _lives,
      score: _score,
    );
    Navigator.of(context).pop(result);
  }

  /// Show result screen/dialog
  Future<void> _showResultScreen() async {
    _timer?.cancel();
    _isPaused = true;
    
    // If no ad was shown at the start, show one now before the result screen
    if (!widget.adShownAtStart && !purchaseService.adsRemoved.value) {
      await interstitialAdService.showInterstitialAd(forceLoad: true);
      // Small delay after ad dismissal
      await Future.delayed(const Duration(milliseconds: 300));
    }

    if (!mounted) return;
    
    final result = QuizResult(
      totalQuestions: _selectedQuestions.length,
      correctAnswers: _correctCount,
      wrongAnswers: _wrongCount,
      remainingLives: _lives,
      score: _score,
    );
    
    final percentage = result.totalQuestions == 0
        ? 0
        : (result.correctAnswers / result.totalQuestions * 100).round();
    final stars = percentage >= 80
        ? 3
        : percentage >= 60
            ? 2
            : percentage >= 30
                ? 1
                : 0;
    HapticFeedback.mediumImpact();

    showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: GlowColors.deepNight.withValues(alpha: 0.8),
      builder: (context) => CustomDialog(
        title: stars == 3
            ? 'Brilliant run!'
            : stars == 2
                ? 'Nice work!'
                : 'Run complete',
        iconColor: widget.accent,
        primaryButtonText: 'Collect +${result.score} XP',
        onPrimaryPressed: () {
          Navigator.of(context).pop();
          Navigator.of(context).pop(result);
        },
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(3, (i) {
                final on = i < stars;
                return TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: 1),
                  duration: Duration(milliseconds: 500 + i * 250),
                  curve: Curves.elasticOut,
                  builder: (context, t, child) =>
                      Transform.scale(scale: on ? t : 1, child: child),
                  child: Padding(
                    padding: EdgeInsets.only(
                      left: 4,
                      right: 4,
                      bottom: i == 1 ? 14 : 0,
                    ),
                    child: Icon(
                      on ? Icons.star_rounded : Icons.star_outline_rounded,
                      size: i == 1 ? 64 : 48,
                      color: on ? GlowColors.gold : GlowColors.mistFaint,
                      shadows: on
                          ? [
                              Shadow(
                                color: GlowColors.gold.withValues(alpha: 0.7),
                                blurRadius: 18,
                              ),
                            ]
                          : null,
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(height: 6),
            Text('${result.score}', style: GlowText.display(size: 44)),
            Text('POINTS', style: GlowText.label(size: 11, color: GlowColors.mistMuted)),
            const SizedBox(height: 18),
            Row(
              children: [
                _buildResultTile(Icons.check_rounded, '${result.correctAnswers}', 'Correct', GlowColors.glow),
                const SizedBox(width: 8),
                _buildResultTile(Icons.close_rounded, '${result.wrongAnswers}', 'Wrong', GlowColors.pink),
                const SizedBox(width: 8),
                _buildResultTile(Icons.percent_rounded, '$percentage', 'Accuracy', GlowColors.cyan),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                _buildResultTile(Icons.favorite_rounded, '${result.remainingLives}', 'Hearts left', GlowColors.pink),
                const SizedBox(width: 8),
                _buildResultTile(Icons.local_fire_department_rounded, 'x$_bestCombo', 'Best combo', GlowColors.orange),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultTile(IconData icon, String value, String label, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          color: GlowColors.deepNight.withValues(alpha: 0.4),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withValues(alpha: 0.25)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 18),
            const SizedBox(height: 4),
            Text(value, style: GlowText.number(size: 20)),
            Text(label, style: GlowText.caption(size: 11), maxLines: 1),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _share() {
    appShareService.shareApp(
      context,
      extraText: 'Practice Flutter quizzes in this learning app.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final accent = widget.accent;

    if (_selectedQuestions.isEmpty) {
      return Scaffold(
        bottomNavigationBar: const SafeArea(
          top: false,
          child: BannerAdWidget(),
        ),
        body: GlowBackground(
          accent: accent,
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                children: [
                  Row(
                    children: [
                      GlowIconButton(
                        icon: Icons.chevron_left_rounded,
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                      const Spacer(),
                      GlowIconButton(icon: Icons.ios_share_rounded, onPressed: _share),
                    ],
                  ),
                  Expanded(
                    child: Center(
                      child: Text('No questions available', style: GlowText.title()),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    final question = _selectedQuestions[_currentQuestionIndex];
    final progress = (_currentQuestionIndex + 1) / _selectedQuestions.length;
    final lowTime = _timeRemaining <= 5;
    final timerColor = lowTime ? GlowColors.pink : accent;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, dynamic result) async {
        if (didPop) return;

        if (!mounted) return;
        final navigator = Navigator.of(context);

        // Show confirmation dialog before exiting
        final shouldExit = await showDialog<bool>(
          context: context,
          barrierColor: GlowColors.deepNight.withValues(alpha: 0.8),
          builder: (context) => CustomDialog(
            title: 'Leave this run?',
            message: 'Your points from this run will be lost.',
            icon: Icons.logout_rounded,
            iconColor: GlowColors.orange,
            primaryButtonText: 'Keep playing',
            onPrimaryPressed: () => Navigator.of(context).pop(false),
            secondaryButtonText: 'Quit',
            onSecondaryPressed: () => Navigator.of(context).pop(true),
          ),
        );

        if (shouldExit == true && mounted) {
          _timer?.cancel();
          navigator.pop();
        }
      },
      child: Scaffold(
        bottomNavigationBar: const SafeArea(
          top: false,
          child: BannerAdWidget(),
        ),
        body: GlowBackground(
          accent: accent,
          child: SafeArea(
            bottom: false,
            child: _isPaused
                ? Center(child: CircularProgressIndicator(color: accent))
                : Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(18, 14, 18, 0),
                        child: Row(
                          children: [
                            GlowIconButton(
                              icon: Icons.close_rounded,
                              tooltip: 'Quit',
                              onPressed: () => Navigator.of(context).maybePop(),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'QUESTION ${_currentQuestionIndex + 1} / ${_selectedQuestions.length}',
                                    style: GlowText.label(size: 10, color: accent),
                                  ),
                                  Text(
                                    widget.title ?? 'Quiz',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: GlowText.title(size: 17),
                                  ),
                                ],
                              ),
                            ),
                            GlowIconButton(
                              icon: Icons.ios_share_rounded,
                              tooltip: 'Share app',
                              onPressed: _share,
                            ),
                            const SizedBox(width: 8),
                            _buildHearts(),
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(18, 16, 18, 0),
                        child: GlowProgressBar(
                          value: progress,
                          color: accent,
                          height: 6,
                          showKnob: false,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(18, 16, 18, 0),
                        child: Row(
                          children: [
                            AnimatedScale(
                              scale: lowTime ? 1.08 : 1,
                              duration: const Duration(milliseconds: 250),
                              child: GlowRing(
                                value: _timeRemaining / widget.timerDurationSeconds,
                                color: timerColor,
                                size: 62,
                                stroke: 5,
                                child: Text(
                                  '$_timeRemaining',
                                  style: GlowText.number(size: 22, color: timerColor),
                                ),
                              ),
                            ),
                            const Spacer(),
                            AnimatedSwitcher(
                              duration: const Duration(milliseconds: 300),
                              transitionBuilder: (child, a) =>
                                  ScaleTransition(scale: a, child: child),
                              child: _combo >= 2
                                  ? StatChip(
                                      key: ValueKey('combo$_combo'),
                                      icon: Icons.local_fire_department_rounded,
                                      value: 'x$_combo',
                                      color: GlowColors.orange,
                                      tooltip: 'Combo',
                                    )
                                  : const SizedBox.shrink(),
                            ),
                            const SizedBox(width: 8),
                            StatChip(
                              icon: Icons.bolt_rounded,
                              value: '$_score',
                              color: GlowColors.gold,
                              tooltip: 'Points',
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 350),
                          layoutBuilder: (current, previous) => Stack(
                            alignment: Alignment.topCenter,
                            children: [...previous, if (current != null) current],
                          ),
                          transitionBuilder: (child, animation) => FadeTransition(
                            opacity: animation,
                            child: SlideTransition(
                              position: Tween<Offset>(
                                begin: const Offset(0.08, 0),
                                end: Offset.zero,
                              ).animate(animation),
                              child: child,
                            ),
                          ),
                          child: SingleChildScrollView(
                            key: ValueKey(_currentQuestionIndex),
                            padding: const EdgeInsets.fromLTRB(18, 18, 18, 24),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                GlassCard(
                                  accent: accent,
                                  glowing: true,
                                  padding: const EdgeInsets.all(20),
                                  child: SizedBox(
                                    width: double.infinity,
                                    child: Text(
                                      question.que,
                                      style: GlowText.title(size: 20),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 18),
                                ...List.generate(question.options.length, (index) {
                                  return Padding(
                                    padding: const EdgeInsets.only(bottom: 10.0),
                                    child: _AnswerButton(
                                      option: question.options[index],
                                      index: index,
                                      correctIndex: question.ans,
                                      isAnswered: _isAnswered,
                                      selectedOptionIndex: _selectedOptionIndex,
                                      accent: accent,
                                      onTap: () => _handleAnswer(index),
                                    ),
                                  );
                                }),
                                if (_isAnswered &&
                                    _selectedOptionIndex != null &&
                                    (question.explain?.trim().isNotEmpty ??
                                        false))
                                  _ExplanationCard(
                                    text: question.explain!,
                                    correct:
                                        _selectedOptionIndex == question.ans,
                                    isLast: _currentQuestionIndex ==
                                        _selectedQuestions.length - 1,
                                    onContinue: _advanceAfterAnswer,
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }

  Widget _buildHearts() {
    return Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        color: GlowColors.moss.withValues(alpha: 0.9),
        border: Border.all(color: GlowColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(3, (index) {
          final alive = index < _lives;
          return AnimatedScale(
            scale: alive ? 1 : 0.8,
            duration: const Duration(milliseconds: 300),
            curve: Curves.elasticOut,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: Icon(
                alive ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                color: alive ? GlowColors.pink : GlowColors.mistFaint,
                size: 20,
              ),
            ),
          );
        }),
      ),
    );
  }
}

/// Answer option row.
/// Lights up Glow for the right answer and Pink for a wrong pick.
class _AnswerButton extends StatelessWidget {
  final String option;
  final int index;
  final int correctIndex;
  final bool isAnswered;
  final int? selectedOptionIndex;
  final Color accent;
  final VoidCallback onTap;

  const _AnswerButton({
    required this.option,
    required this.index,
    required this.correctIndex,
    required this.isAnswered,
    required this.selectedOptionIndex,
    required this.accent,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    const optionLetters = ['A', 'B', 'C', 'D', 'E', 'F'];
    final isSelected = index == selectedOptionIndex;
    final isCorrect = index == correctIndex;

    Color? stateColor;
    IconData? icon;
    if (isAnswered && isCorrect) {
      stateColor = GlowColors.glow;
      icon = Icons.check_circle_rounded;
    } else if (isAnswered && isSelected) {
      stateColor = GlowColors.pink;
      icon = Icons.cancel_rounded;
    }
    final dimmed = isAnswered && stateColor == null;
    final letter = index < optionLetters.length ? optionLetters[index] : '${index + 1}';

    return AnimatedOpacity(
      opacity: dimmed ? 0.45 : 1,
      duration: const Duration(milliseconds: 250),
      child: AnimatedScale(
        scale: stateColor != null ? 1.02 : 1,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOutBack,
        child: Pressable(
          onTap: isAnswered ? null : onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: stateColor == null
                    ? [
                        GlowColors.mossLight.withValues(alpha: 0.8),
                        GlowColors.moss.withValues(alpha: 0.85),
                      ]
                    : [
                        Color.lerp(GlowColors.moss, stateColor, 0.35)!,
                        Color.lerp(GlowColors.forest, stateColor, 0.12)!,
                      ],
              ),
              border: Border.all(
                color: stateColor ?? GlowColors.border,
                width: stateColor == null ? 1 : 1.6,
              ),
              boxShadow: stateColor == null
                  ? null
                  : [
                      BoxShadow(
                        color: stateColor.withValues(alpha: 0.35),
                        blurRadius: 20,
                        spreadRadius: -4,
                      ),
                    ],
            ),
            child: Row(
              children: [
                IconTile(
                  text: letter,
                  color: stateColor ?? accent,
                  size: 40,
                  filled: stateColor != null,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    option,
                    style: GlowText.body(size: 15, weight: FontWeight.w700),
                  ),
                ),
                if (icon != null)
                  Padding(
                    padding: const EdgeInsets.only(left: 10),
                    child: Icon(icon, color: stateColor, size: 24),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Sample quiz data for testing
/// 
/// This is embedded in the code for easy testing.
/// In production, you would load this from a JSON file or API.
final List<Map<String, dynamic>> sampleQuizData = [
  {
    "que": "What is Flutter?",
    "options": [
      "A mobile app development framework",
      "A database management system",
      "A web server framework",
      "A programming language"
    ],
    "ans": 0
  },
  {
    "que": "Which programming language does Flutter use?",
    "options": [
      "Java",
      "Dart",
      "Kotlin",
      "Swift"
    ],
    "ans": 1
  },
  {
    "que": "What is a Widget in Flutter?",
    "options": [
      "A UI component",
      "A database table",
      "A network request",
      "A file system"
    ],
    "ans": 0
  },
  {
    "que": "What is the main function used for in Flutter?",
    "options": [
      "To define routes",
      "To initialize the app",
      "To handle user input",
      "To manage state"
    ],
    "ans": 1
  },
  {
    "que": "Which widget is used for layout in Flutter?",
    "options": [
      "Container",
      "Row and Column",
      "Text",
      "Button"
    ],
    "ans": 1
  },
  {
    "que": "What is Hot Reload in Flutter?",
    "options": [
      "A debugging tool",
      "A way to update UI without restarting",
      "A build system",
      "A testing framework"
    ],
    "ans": 1
  },
  {
    "que": "What is the purpose of setState()?",
    "options": [
      "To navigate between screens",
      "To update the UI when state changes",
      "To make API calls",
      "To store data"
    ],
    "ans": 1
  },
  {
    "que": "Which widget is used for scrolling lists?",
    "options": [
      "Column",
      "Row",
      "ListView",
      "Container"
    ],
    "ans": 2
  },
  {
    "que": "What is a StatelessWidget?",
    "options": [
      "A widget that can change",
      "A widget that cannot change",
      "A widget with state",
      "A widget for animations"
    ],
    "ans": 1
  },
  {
    "que": "What is a StatefulWidget?",
    "options": [
      "A widget that cannot change",
      "A widget that can change over time",
      "A widget without state",
      "A widget for static content"
    ],
    "ans": 1
  },
  {
    "que": "What is the MaterialApp widget used for?",
    "options": [
      "To create a single screen",
      "To create the app structure",
      "To handle navigation only",
      "To manage state"
    ],
    "ans": 1
  },
  {
    "que": "What is the Scaffold widget used for?",
    "options": [
      "To create the app structure",
      "To create a basic page layout",
      "To handle navigation",
      "To manage state"
    ],
    "ans": 1
  },
  {
    "que": "What is the purpose of Navigator?",
    "options": [
      "To manage state",
      "To navigate between screens",
      "To handle user input",
      "To make API calls"
    ],
    "ans": 1
  },
  {
    "que": "What is the BuildContext used for?",
    "options": [
      "To store data",
      "To locate widgets in the tree",
      "To handle animations",
      "To make network requests"
    ],
    "ans": 1
  },
  {
    "que": "What is the purpose of async/await in Flutter?",
    "options": [
      "To handle synchronous operations",
      "To handle asynchronous operations",
      "To manage state",
      "To create animations"
    ],
    "ans": 1
  },
  {
    "que": "What is the Future widget used for?",
    "options": [
      "To handle synchronous operations",
      "To handle asynchronous operations",
      "To manage state",
      "To create layouts"
    ],
    "ans": 1
  },
  {
    "que": "What is the purpose of pubspec.yaml?",
    "options": [
      "To define app configuration",
      "To manage dependencies",
      "To handle navigation",
      "To manage state"
    ],
    "ans": 1
  },
  {
    "que": "What is the purpose of the const keyword?",
    "options": [
      "To make widgets mutable",
      "To create compile-time constants",
      "To handle state",
      "To create animations"
    ],
    "ans": 1
  },
  {
    "que": "What is the purpose of the key parameter?",
    "options": [
      "To identify widgets uniquely",
      "To handle navigation",
      "To manage state",
      "To create animations"
    ],
    "ans": 0
  },
  {
    "que": "What is the purpose of the Theme widget?",
    "options": [
      "To handle navigation",
      "To define app-wide styling",
      "To manage state",
      "To create animations"
    ],
    "ans": 1
  },
];
/// Shown under the options after answering a question that has an
/// explanation. The quiz waits here until the player taps Continue.
class _ExplanationCard extends StatelessWidget {
  const _ExplanationCard({
    required this.text,
    required this.correct,
    required this.isLast,
    required this.onContinue,
  });

  final String text;
  final bool correct;
  final bool isLast;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    final color = correct ? GlowColors.success : GlowColors.gold;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOutCubic,
      builder: (context, t, child) => Opacity(
        opacity: t,
        child: Transform.translate(offset: Offset(0, 16 * (1 - t)), child: child),
      ),
      child: Padding(
        padding: const EdgeInsets.only(top: 6),
        child: GlassCard(
          accent: color,
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    correct
                        ? Icons.lightbulb_rounded
                        : Icons.tips_and_updates_rounded,
                    color: color,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    correct ? 'WHY IT\'S RIGHT' : 'REMEMBER THIS',
                    style: GlowText.label(color: color),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                text,
                style: GlowText.body(size: 14.5, color: GlowColors.mist),
              ),
              const SizedBox(height: 14),
              GlowButton(
                label: isLast ? 'See results' : 'Continue',
                icon: isLast
                    ? Icons.emoji_events_rounded
                    : Icons.arrow_forward_rounded,
                color: color,
                height: 48,
                onPressed: onContinue,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../services/performance_service.dart';
import '../theme/glow_theme.dart';
import 'custom_dialog.dart';
import 'glow_widgets.dart';

/// Shows the "+XP" toast and, when a level was reached, a level-up dialog.
Future<void> celebrateXp(
  BuildContext context,
  XpGain? gain, {
  String? reason,
  Color color = GlowColors.glow,
}) async {
  if (gain == null || gain.xp <= 0) return;
  HapticFeedback.mediumImpact();
  showGlowToast(
    context,
    message: '+${gain.xp} XP${reason == null ? '' : ' · $reason'}',
    icon: Icons.bolt_rounded,
    color: color,
  );
  if (!gain.leveledUp) return;
  await Future.delayed(const Duration(milliseconds: 500));
  if (!context.mounted) return;
  HapticFeedback.heavyImpact();
  await showDialog<void>(
    context: context,
    barrierColor: GlowColors.deepNight.withValues(alpha: 0.8),
    builder: (ctx) => CustomDialog(
      title: 'Level ${gain.levelAfter}!',
      message: 'You are now a ${performanceService.rankTitle}. Keep growing.',
      icon: Icons.military_tech_rounded,
      iconColor: GlowColors.gold,
      primaryButtonText: 'Keep going',
      onPrimaryPressed: () => Navigator.of(ctx).pop(),
    ),
  );
}

/// An achievement shown on the progress screen.
class Achievement {
  final String title;
  final String description;
  final IconData icon;
  final Color color;
  final bool unlocked;

  const Achievement({
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
    required this.unlocked,
  });
}

List<Achievement> computeAchievements({required int completedBranches}) {
  final p = performanceService;
  final perfectQuiz = p.quizScores.values.any((s) => s >= 100);
  return [
    Achievement(
      title: 'First steps',
      description: 'Finish 1 lesson',
      icon: Icons.directions_walk_rounded,
      color: GlowColors.lime,
      unlocked: p.lessonsRead >= 1,
    ),
    Achievement(
      title: 'Bookworm',
      description: 'Finish 10 lessons',
      icon: Icons.menu_book_rounded,
      color: GlowColors.cyan,
      unlocked: p.lessonsRead >= 10,
    ),
    Achievement(
      title: 'Scholar',
      description: 'Finish 50 lessons',
      icon: Icons.school_rounded,
      color: GlowColors.violet,
      unlocked: p.lessonsRead >= 50,
    ),
    Achievement(
      title: 'Challenger',
      description: 'Play a quiz',
      icon: Icons.sports_esports_rounded,
      color: GlowColors.orange,
      unlocked: p.quizzesPlayed >= 1,
    ),
    Achievement(
      title: 'Perfect',
      description: 'Score 100% on a quiz',
      icon: Icons.workspace_premium_rounded,
      color: GlowColors.gold,
      unlocked: perfectQuiz,
    ),
    Achievement(
      title: 'On fire',
      description: '3-day streak',
      icon: Icons.local_fire_department_rounded,
      color: GlowColors.orange,
      unlocked: p.bestStreak >= 3,
    ),
    Achievement(
      title: 'Unstoppable',
      description: '7-day streak',
      icon: Icons.whatshot_rounded,
      color: GlowColors.pink,
      unlocked: p.bestStreak >= 7,
    ),
    Achievement(
      title: 'Path master',
      description: 'Complete a branch',
      icon: Icons.emoji_events_rounded,
      color: GlowColors.gold,
      unlocked: completedBranches >= 1,
    ),
  ];
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../services/achievement_service.dart';
import '../services/performance_service.dart';
import '../theme/glow_theme.dart';
import 'custom_dialog.dart';
import 'glow_widgets.dart';

/// Snapshot of the player's XP and level, taken before an action so the
/// reward can be shown afterwards.
class XpSnapshot {
  final int xp;
  final int level;

  XpSnapshot()
      : xp = performanceService.totalXp,
        level = performanceService.level;
}

/// Re-checks achievements and celebrates whatever was earned since [before]:
/// a "+XP" toast, a level-up dialog and one toast per new achievement.
Future<void> celebrateProgress(
  BuildContext context,
  XpSnapshot before, {
  String? reason,
  Color color = GlowColors.glow,
  bool dailyChallengeCompleted = false,
}) async {
  final newly = await achievementService.checkAndUnlock(
    readCount: performanceService.readAssets.length,
    streakCount: performanceService.streakCount,
    totalXp: performanceService.totalXp,
    level: performanceService.level,
    quizScores: performanceService.quizScores,
    dailyChallengeCompleted: dailyChallengeCompleted,
  );
  if (!context.mounted) return;

  final gained = performanceService.totalXp - before.xp;
  if (gained > 0) {
    HapticFeedback.mediumImpact();
    showGlowToast(
      context,
      message: '+$gained XP${reason == null ? '' : ' · $reason'}',
      icon: Icons.bolt_rounded,
      color: color,
    );
  } else if (reason != null) {
    showGlowToast(context, message: reason, icon: Icons.check_rounded, color: color);
  }

  for (final a in newly) {
    showGlowToast(
      context,
      message: 'Achievement unlocked: ${a.name}!',
      icon: a.icon,
      color: GlowColors.gold,
      replace: false,
    );
  }

  if (performanceService.level > before.level) {
    await Future.delayed(const Duration(milliseconds: 500));
    if (!context.mounted) return;
    HapticFeedback.heavyImpact();
    await showDialog<void>(
      context: context,
      barrierColor: GlowColors.deepNight.withValues(alpha: 0.8),
      builder: (ctx) => CustomDialog(
        title: 'Level up!',
        message: 'You are now ${performanceService.levelName}. Keep going!',
        icon: Icons.military_tech_rounded,
        iconColor: GlowColors.gold,
        primaryButtonText: 'Keep going',
        onPrimaryPressed: () => Navigator.of(ctx).pop(),
      ),
    );
  }
}

/// Short helper for the "loading" dialog used before quizzes.
Widget glowLoadingDialog(String title, String message) => CustomDialog(
      title: title,
      message: message,
      child: const Padding(
        padding: EdgeInsets.symmetric(vertical: 8),
        child: CircularProgressIndicator(color: GlowColors.glow),
      ),
    );

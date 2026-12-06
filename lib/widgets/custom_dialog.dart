import 'package:flutter/material.dart';

import '../theme/glow_theme.dart';
import 'glow_widgets.dart';

/// Glass dialog in the violet-nebula style.
///
/// [gradientColors] is kept for compatibility: its first colour tints the
/// dialog's border and glow.
class CustomDialog extends StatelessWidget {
  final String title;
  final String? message;
  final IconData? icon;
  final Color? iconColor;
  final List<Color>? gradientColors;
  final String? primaryButtonText;
  final VoidCallback? onPrimaryPressed;
  final String? secondaryButtonText;
  final VoidCallback? onSecondaryPressed;
  final Widget? child;
  final bool showCloseButton;

  const CustomDialog({
    super.key,
    required this.title,
    this.message,
    this.icon,
    this.iconColor,
    this.gradientColors,
    this.primaryButtonText,
    this.onPrimaryPressed,
    this.secondaryButtonText,
    this.onSecondaryPressed,
    this.child,
    this.showCloseButton = false,
  });

  @override
  Widget build(BuildContext context) {
    final accent = gradientColors?.first ??
        (iconColor == null || iconColor == Colors.white ? GlowColors.glow : iconColor!);

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0.85, end: 1),
        duration: const Duration(milliseconds: 450),
        curve: Curves.elasticOut,
        builder: (context, s, child) => Transform.scale(scale: s, child: child),
        child: GlassCard(
          accent: accent,
          glowing: true,
          padding: const EdgeInsets.fromLTRB(22, 26, 22, 22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                IconTile(icon: icon, color: accent, size: 68, filled: true),
                const SizedBox(height: 18),
              ],
              Text(
                title,
                style: GlowText.title(size: 26),
                textAlign: TextAlign.center,
              ),
              if (message != null) ...[
                const SizedBox(height: 10),
                Text(
                  message!,
                  style: GlowText.body(color: GlowColors.mistMuted, size: 15),
                  textAlign: TextAlign.center,
                ),
              ],
              if (child != null) ...[
                const SizedBox(height: 20),
                child!,
              ],
              if (primaryButtonText != null && onPrimaryPressed != null) ...[
                const SizedBox(height: 24),
                Row(
                  children: [
                    if (secondaryButtonText != null) ...[
                      Expanded(
                        child: GhostButton(
                          label: secondaryButtonText!,
                          onPressed: onSecondaryPressed ??
                              () => Navigator.of(context).pop(),
                        ),
                      ),
                      const SizedBox(width: 12),
                    ],
                    Expanded(
                      child: GlowButton(
                        label: primaryButtonText!,
                        onPressed: onPrimaryPressed,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

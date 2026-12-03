import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/glow_theme.dart';

/// Full-screen night-forest backdrop: deep gradient, a soft glow at the top
/// tinted by [accent], and a faint hex pattern at the bottom.
class GlowBackground extends StatelessWidget {
  final Widget child;
  final Color accent;

  const GlowBackground({
    super.key,
    required this.child,
    this.accent = GlowColors.glow,
  });

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [GlowColors.canopy, GlowColors.forest, GlowColors.deepNight],
          stops: [0, 0.45, 1],
        ),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: const Alignment(0, -1.1),
                    radius: 1.1,
                    colors: [
                      accent.withValues(alpha: 0.16),
                      accent.withValues(alpha: 0.0),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: 220,
            child: IgnorePointer(
              child: CustomPaint(painter: _HexPatternPainter()),
            ),
          ),
          Positioned.fill(child: child),
        ],
      ),
    );
  }
}

class _HexPatternPainter extends CustomPainter {
  const _HexPatternPainter();

  @override
  void paint(Canvas canvas, Size size) {
    const r = 18.0;
    final w = math.sqrt(3) * r;
    final h = 1.5 * r;
    for (var row = 0; row * h < size.height + r; row++) {
      final y = row * h;
      // Fade in towards the bottom.
      final alpha = (y / size.height).clamp(0.0, 1.0) * 0.07;
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = GlowColors.mist.withValues(alpha: alpha);
      final offset = row.isOdd ? w / 2 : 0.0;
      for (var x = -w + offset; x < size.width + w; x += w) {
        final path = Path();
        for (var i = 0; i < 6; i++) {
          final a = math.pi / 180 * (60 * i - 30);
          final p = Offset(x + r * math.cos(a), y + r * math.sin(a));
          i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
        }
        path.close();
        canvas.drawPath(path, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Shrinks slightly while pressed and gives a soft haptic tap.
class Pressable extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final double pressedScale;

  const Pressable({
    super.key,
    required this.child,
    this.onTap,
    this.pressedScale = 0.96,
  });

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _down = false;

  void _set(bool v) {
    if (widget.onTap == null || _down == v) return;
    setState(() => _down = v);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => _set(true),
      onTapCancel: () => _set(false),
      onTapUp: (_) => _set(false),
      onTap: widget.onTap == null
          ? null
          : () {
              HapticFeedback.selectionClick();
              widget.onTap!();
            },
      child: AnimatedScale(
        scale: _down ? widget.pressedScale : 1,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}

/// Frosted moss surface with a thin light border. [accent] tints the
/// surface, border and glow so each branch keeps the same style in its own
/// colour.
class GlassCard extends StatelessWidget {
  final Widget child;
  final Color? accent;
  final EdgeInsetsGeometry padding;
  final double radius;
  final bool glowing;
  final VoidCallback? onTap;

  const GlassCard({
    super.key,
    required this.child,
    this.accent,
    this.padding = const EdgeInsets.all(18),
    this.radius = 24,
    this.glowing = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final tint = accent;
    final top = tint == null
        ? GlowColors.mossLight.withValues(alpha: 0.75)
        : Color.lerp(GlowColors.moss, tint, 0.22)!.withValues(alpha: 0.9);
    final bottom = tint == null
        ? GlowColors.moss.withValues(alpha: 0.8)
        : Color.lerp(GlowColors.forest, tint, 0.06)!.withValues(alpha: 0.92);
    final borderColor = tint == null
        ? GlowColors.border
        : tint.withValues(alpha: glowing ? 0.65 : 0.32);

    final card = Container(
      padding: padding,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [top, bottom],
        ),
        border: Border.all(color: borderColor, width: glowing ? 1.4 : 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.35),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
          if (glowing && tint != null)
            BoxShadow(
              color: tint.withValues(alpha: 0.22),
              blurRadius: 28,
              spreadRadius: -4,
            ),
        ],
      ),
      child: child,
    );

    if (onTap == null) return card;
    return Pressable(onTap: onTap, pressedScale: 0.98, child: card);
  }
}

/// Small rounded-square tile holding an icon (or text), like the settings
/// rows in the reference.
class IconTile extends StatelessWidget {
  final IconData? icon;
  final String? text;
  final Color color;
  final double size;
  final bool filled;

  const IconTile({
    super.key,
    this.icon,
    this.text,
    this.color = GlowColors.mist,
    this.size = 44,
    this.filled = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.3),
        gradient: filled
            ? LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color.lerp(color, Colors.white, 0.25)!, color],
              )
            : LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  color.withValues(alpha: 0.22),
                  color.withValues(alpha: 0.06),
                ],
              ),
        border: Border.all(color: color.withValues(alpha: filled ? 0.9 : 0.3)),
        boxShadow: filled
            ? [
                BoxShadow(
                  color: color.withValues(alpha: 0.45),
                  blurRadius: 16,
                  spreadRadius: -2,
                ),
              ]
            : null,
      ),
      child: icon != null
          ? Icon(
              icon,
              size: size * 0.48,
              color: filled ? GlowColors.deepNight : color,
            )
          : Text(
              text ?? '',
              style: GlowText.number(
                size: size * 0.34,
                color: filled ? GlowColors.deepNight : color,
              ),
            ),
    );
  }
}

/// The one glowing primary action. Uses [color] (Glow by default) as a
/// bright gradient pill with dark text.
class GlowButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final Color color;
  final double height;
  final Widget? trailing;

  const GlowButton({
    super.key,
    required this.label,
    this.icon,
    this.onPressed,
    this.color = GlowColors.glow,
    this.height = 56,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    return Pressable(
      onTap: onPressed,
      child: AnimatedOpacity(
        opacity: enabled ? 1 : 0.45,
        duration: const Duration(milliseconds: 200),
        child: Container(
          height: height,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color.lerp(color, Colors.white, 0.45)!, color],
            ),
            border: Border.all(
              color: Color.lerp(color, Colors.white, 0.6)!.withValues(alpha: 0.8),
            ),
            boxShadow: [
              BoxShadow(
                color: color.withValues(alpha: 0.45),
                blurRadius: 22,
                spreadRadius: -4,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, color: GlowColors.deepNight, size: 22),
                const SizedBox(width: 10),
              ],
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GlowText.title(size: 18, color: GlowColors.deepNight),
                ),
              ),
              if (trailing != null) ...[
                const SizedBox(width: 10),
                trailing!,
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Quiet secondary action: moss surface with a thin outline.
class GhostButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final Color color;
  final double height;

  const GhostButton({
    super.key,
    required this.label,
    this.icon,
    this.onPressed,
    this.color = GlowColors.mist,
    this.height = 56,
  });

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onPressed,
      child: Container(
        height: height,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: GlowColors.moss.withValues(alpha: 0.85),
          border: Border.all(color: color.withValues(alpha: 0.28)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(icon, color: color, size: 20),
              const SizedBox(width: 8),
            ],
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GlowText.body(size: 15, color: color, weight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Rounded-square glass icon button (back button, share, etc).
class GlowIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onPressed;
  final String? tooltip;
  final Color color;

  const GlowIconButton({
    super.key,
    required this.icon,
    this.onPressed,
    this.tooltip,
    this.color = GlowColors.mist,
  });

  @override
  Widget build(BuildContext context) {
    final button = Pressable(
      onTap: onPressed,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              GlowColors.mossLight.withValues(alpha: 0.9),
              GlowColors.moss.withValues(alpha: 0.9),
            ],
          ),
          border: Border.all(color: GlowColors.border),
        ),
        child: Icon(icon, color: color, size: 20),
      ),
    );
    if (tooltip == null) return button;
    return Tooltip(message: tooltip!, child: button);
  }
}

/// Small rounded pill — used for values ("8:00 PM"), levels and rewards.
class GlowPill extends StatelessWidget {
  final String text;
  final Color color;
  final IconData? icon;
  final bool solid;

  const GlowPill({
    super.key,
    required this.text,
    this.color = GlowColors.cyan,
    this.icon,
    this.solid = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: solid ? color : color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: solid ? 1 : 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: solid ? GlowColors.deepNight : color),
            const SizedBox(width: 4),
          ],
          Text(
            text,
            style: GlowText.caption(
              size: 12,
              color: solid ? GlowColors.deepNight : color,
            ).copyWith(fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

/// Counter chip shown in headers (like the seed counter).
class StatChip extends StatelessWidget {
  final IconData icon;
  final String value;
  final Color color;
  final String? tooltip;

  const StatChip({
    super.key,
    required this.icon,
    required this.value,
    this.color = GlowColors.gold,
    this.tooltip,
  });

  @override
  Widget build(BuildContext context) {
    final chip = Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        color: GlowColors.moss.withValues(alpha: 0.9),
        border: Border.all(color: GlowColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(width: 6),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            transitionBuilder: (child, anim) => ScaleTransition(
              scale: anim,
              child: FadeTransition(opacity: anim, child: child),
            ),
            child: Text(
              value,
              key: ValueKey(value),
              style: GlowText.number(size: 16),
            ),
          ),
        ],
      ),
    );
    if (tooltip == null) return chip;
    return Tooltip(message: tooltip!, child: chip);
  }
}

/// Slider-like progress bar: dark track, gradient fill and a glowing knob.
class GlowProgressBar extends StatelessWidget {
  final double value;
  final Color color;
  final double height;
  final bool showKnob;

  const GlowProgressBar({
    super.key,
    required this.value,
    this.color = GlowColors.glow,
    this.height = 8,
    this.showKnob = true,
  });

  @override
  Widget build(BuildContext context) {
    final v = value.clamp(0.0, 1.0);
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final knob = height + 10;
        return SizedBox(
          height: showKnob ? knob : height,
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: v),
            duration: const Duration(milliseconds: 700),
            curve: Curves.easeOutCubic,
            builder: (context, t, _) {
              return Stack(
                alignment: Alignment.centerLeft,
                clipBehavior: Clip.none,
                children: [
                  Container(
                    height: height,
                    decoration: BoxDecoration(
                      color: GlowColors.deepNight.withValues(alpha: 0.7),
                      borderRadius: BorderRadius.circular(height),
                    ),
                  ),
                  Container(
                    height: height,
                    width: math.max(t * width, t > 0 ? height : 0),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(height),
                      gradient: LinearGradient(
                        colors: [color.withValues(alpha: 0.55), color],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: color.withValues(alpha: 0.45),
                          blurRadius: 10,
                        ),
                      ],
                    ),
                  ),
                  if (showKnob && t > 0)
                    Positioned(
                      left: (t * width - knob / 2).clamp(0.0, width - knob),
                      child: Container(
                        width: knob,
                        height: knob,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: GlowColors.mist,
                          border: Border.all(color: color, width: 3),
                          boxShadow: [
                            BoxShadow(
                              color: color.withValues(alpha: 0.7),
                              blurRadius: 12,
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        );
      },
    );
  }
}

/// Circular progress ring with content in the middle.
class GlowRing extends StatelessWidget {
  final double value;
  final Color color;
  final double size;
  final double stroke;
  final Widget? child;

  const GlowRing({
    super.key,
    required this.value,
    this.color = GlowColors.glow,
    this.size = 56,
    this.stroke = 5,
    this.child,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: value.clamp(0.0, 1.0)),
        duration: const Duration(milliseconds: 800),
        curve: Curves.easeOutCubic,
        builder: (context, t, _) => CustomPaint(
          painter: _RingPainter(t, color, stroke),
          child: Center(child: child),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  final double value;
  final Color color;
  final double stroke;

  _RingPainter(this.value, this.color, this.stroke);

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final deflated = rect.deflate(stroke / 2);
    canvas.drawArc(
      deflated,
      0,
      math.pi * 2,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..color = GlowColors.deepNight.withValues(alpha: 0.7),
    );
    if (value <= 0) return;
    canvas.drawArc(
      deflated,
      -math.pi / 2,
      math.pi * 2 * value,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round
        ..color = color
        ..maskFilter = const MaskFilter.blur(BlurStyle.solid, 3),
    );
  }

  @override
  bool shouldRepaint(covariant _RingPainter old) =>
      old.value != value || old.color != color;
}

/// Uppercase tracked label, e.g. "SOUND", "BOOSTERS".
class SectionLabel extends StatelessWidget {
  final String text;
  final Color color;
  final Widget? trailing;

  const SectionLabel(
    this.text, {
    super.key,
    this.color = GlowColors.mistMuted,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 12),
      child: Row(
        children: [
          Expanded(
            child: Text(text.toUpperCase(), style: GlowText.label(color: color, size: 11)),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

/// Fades and slides its child in, staggered by [index].
class EntranceAnimation extends StatelessWidget {
  final Widget child;
  final int index;

  const EntranceAnimation({super.key, required this.child, this.index = 0});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 380 + math.min(index, 8) * 70),
      curve: Curves.easeOutCubic,
      builder: (context, t, child) => Opacity(
        opacity: t,
        child: Transform.translate(offset: Offset(0, (1 - t) * 24), child: child),
      ),
      child: child,
    );
  }
}

/// Floating toast for rewards ("+20 XP", "Level up!").
void showGlowToast(
  BuildContext context, {
  required String message,
  IconData icon = Icons.auto_awesome_rounded,
  Color color = GlowColors.glow,
  bool replace = true,
}) {
  final messenger = ScaffoldMessenger.maybeOf(context);
  if (messenger == null) return;
  if (replace) messenger.hideCurrentSnackBar();
  messenger.showSnackBar(
      SnackBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        duration: const Duration(milliseconds: 2600),
        padding: EdgeInsets.zero,
        shape: const RoundedRectangleBorder(),
        content: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0.85, end: 1),
          duration: const Duration(milliseconds: 420),
          curve: Curves.elasticOut,
          builder: (context, s, child) => Transform.scale(scale: s, child: child),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              color: GlowColors.mossLight,
              border: Border.all(color: color.withValues(alpha: 0.6)),
              boxShadow: [
                BoxShadow(color: color.withValues(alpha: 0.3), blurRadius: 20),
              ],
            ),
            child: Row(
              children: [
                IconTile(icon: icon, color: color, size: 34, filled: true),
                const SizedBox(width: 12),
                Expanded(child: Text(message, style: GlowText.body(size: 14))),
              ],
            ),
          ),
        ),
      ),
    );
}

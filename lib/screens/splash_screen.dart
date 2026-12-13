import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/glow_theme.dart';

/// Size of the logo box, in logical pixels. It matches the Android launch
/// screen (the adaptive icon drawn at 240dp), so the hand-over from the
/// native splash to this screen does not jump.
const double kSplashLogoSize = 240;

/// The animated splash shown while the app starts up.
///
/// It runs [boot] and calls [onReady] once both [boot] has finished and the
/// intro animation has played, whichever is later. If [boot] throws, the
/// error is reported and [onReady] is still called, so the splash never
/// hangs.
class SplashScreen extends StatefulWidget {
  const SplashScreen({
    super.key,
    required this.boot,
    required this.onReady,
    this.minDuration = const Duration(milliseconds: 1600),
  });

  final Future<void> Function() boot;
  final VoidCallback onReady;
  final Duration minDuration;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _intro = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  )..forward();

  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  )..repeat(reverse: true);

  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    final minimum = Future<void>.delayed(widget.minDuration);
    try {
      await widget.boot();
    } catch (e, st) {
      FlutterError.reportError(FlutterErrorDetails(exception: e, stack: st));
    }
    await minimum;
    if (mounted) widget.onReady();
  }

  @override
  void dispose() {
    _intro.dispose();
    _pulse.dispose();
    super.dispose();
  }

  Animation<double> _interval(double begin, double end, [Curve curve = Curves.easeOutCubic]) =>
      CurvedAnimation(parent: _intro, curve: Interval(begin, end, curve: curve));

  @override
  Widget build(BuildContext context) {
    final level = _interval(0.0, 0.7);
    final star = _interval(0.45, 0.85, Curves.elasticOut);
    final text = _interval(0.3, 0.8);

    return Scaffold(
      backgroundColor: GlowColors.forest,
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(0, -0.2),
            radius: 1.0,
            colors: [GlowColors.canopy, GlowColors.forest, GlowColors.deepNight],
            stops: [0.0, 0.55, 1.0],
          ),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            // The logo sits exactly in the middle, like the native splash.
            Center(
              child: AnimatedBuilder(
                animation: Listenable.merge([_intro, _pulse]),
                builder: (context, _) => CustomPaint(
                  size: const Size.square(kSplashLogoSize),
                  painter: AppLogoPainter(
                    level: level.value,
                    star: star.value,
                    glow: 0.75 + 0.25 * _pulse.value,
                  ),
                ),
              ),
            ),
            Align(
              alignment: Alignment.center,
              child: Padding(
                padding: const EdgeInsets.only(top: kSplashLogoSize + 24),
                child: FadeTransition(
                  opacity: text,
                  child: SlideTransition(
                    position: Tween(
                      begin: const Offset(0, 0.25),
                      end: Offset.zero,
                    ).animate(text),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Javagorithms',
                          style: GlowText.display(size: 30),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'LEARN  ·  PLAY  ·  LEVEL UP',
                          style: GlowText.label(size: 12),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 56,
              child: Center(
                child: FadeTransition(
                  opacity: text,
                  child: const _LoadingDots(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Three dots that light up in turn while the app loads.
class _LoadingDots extends StatefulWidget {
  const _LoadingDots();

  @override
  State<_LoadingDots> createState() => _LoadingDotsState();
}

class _LoadingDotsState extends State<_LoadingDots>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < 3; i++)
            Builder(builder: (context) {
              final t = (_c.value - i / 3) % 1.0;
              final on = math.max(0.0, 1 - (t * 3 - 0.5).abs() * 2);
              return Container(
                width: 8,
                height: 8,
                margin: const EdgeInsets.symmetric(horizontal: 5),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color.lerp(GlowColors.mossLight, GlowColors.glow, on),
                  boxShadow: [
                    BoxShadow(
                      color: GlowColors.glow.withValues(alpha: 0.6 * on),
                      blurRadius: 10,
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }
}

/// Draws the app icon's art: a `</>` inside a level ring with a gold star.
///
/// Proportions match docs/app_icon_generator.py, so the splash and the
/// launcher icon look the same. [level] fills the ring (0 to 1 of its
/// three-quarter arc), [star] pops the star in, [glow] scales the halo.
class AppLogoPainter extends CustomPainter {
  AppLogoPainter({this.level = 1, this.star = 1, this.glow = 1});

  // Tree node centres, as fractions of the logo size from its centre.
  static const _treeNodes = <(double, double)>[
    (0.0, -0.125),
    (-0.105, -0.005),
    (0.105, -0.005),
    (-0.16, 0.115),
    (-0.05, 0.115),
    (0.05, 0.115),
    (0.16, 0.115),
  ];
  static const _treeEdges = <(int, int)>[
    (0, 1), (0, 2), (1, 3), (1, 4), (2, 5), (2, 6), //
  ];
  static const _searchPath = <(int, int)>[(0, 2), (2, 5)];
  static const _searchHit = 5;

  final double level;
  final double star;
  final double glow;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    final c = size.center(Offset.zero);
    final ringR = s * 0.272;
    final ringW = s * 0.034;

    void drawAll(Paint Function(Color color) paintFor, {bool track = true}) {
      final rect = Rect.fromCircle(center: c, radius: ringR - ringW / 2);
      if (track) {
        canvas.drawArc(
          rect,
          0,
          math.pi * 2,
          false,
          paintFor(GlowColors.glow.withValues(alpha: 0.22))
            ..style = PaintingStyle.stroke
            ..strokeWidth = ringW,
        );
      }
      if (level > 0) {
        canvas.drawArc(
          rect,
          -math.pi / 2,
          math.pi * 1.5 * level.clamp(0.0, 1.0),
          false,
          paintFor(GlowColors.glow)
            ..style = PaintingStyle.stroke
            ..strokeWidth = ringW
            ..strokeCap = StrokeCap.round,
        );
      }

      // Binary tree with a gold search path (root -> right -> left).
      // Same geometry as docs/app_icon_generator.py.
      final nodes = [
        for (final (x, y) in _treeNodes) c + Offset(x * s, y * s),
      ];
      for (final (a, b) in _treeEdges) {
        final onPath = _searchPath.contains((a, b));
        canvas.drawLine(
          nodes[a],
          nodes[b],
          paintFor(onPath ? GlowColors.gold : GlowColors.cyan)
            ..style = PaintingStyle.stroke
            ..strokeWidth = s * 0.02,
        );
      }
      for (var i = 0; i < nodes.length; i++) {
        final color = i == 0
            ? GlowColors.glow
            : i == _searchHit
                ? GlowColors.gold
                : GlowColors.mist;
        canvas.drawCircle(
          nodes[i],
          s * (i == 0 ? 0.042 : 0.032),
          paintFor(color),
        );
      }
      canvas.drawCircle(nodes[0], s * 0.042 * 0.45, paintFor(GlowColors.mist));

      if (star > 0) {
        final sc = Offset(c.dx - ringR * 0.68, c.dy - ringR * 0.68);
        final r = s * 0.054 * star;
        final path = Path();
        for (var i = 0; i < 10; i++) {
          final a = -math.pi / 2 + i * math.pi / 5;
          final rr = i.isEven ? r : r * 0.45;
          final p = sc + Offset(rr * math.cos(a), rr * math.sin(a));
          i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
        }
        canvas.drawPath(path..close(), paintFor(GlowColors.gold));
      }
    }

    // Soft halo first, then the crisp art on top.
    drawAll(
      (color) => Paint()
        ..color = color.withValues(alpha: color.a * 0.55 * glow)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, s * 0.03),
      track: false,
    );
    drawAll((color) => Paint()..color = color..isAntiAlias = true);
  }

  @override
  bool shouldRepaint(AppLogoPainter old) =>
      old.level != level || old.star != star || old.glow != glow;
}

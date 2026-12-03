import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/app_config_service.dart';
import '../theme/glow_theme.dart';
import '../widgets/glow_widgets.dart';

const String seenOnboardingKey = 'seen_onboarding';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  int _page = 0;

  static const _pages = [
    _PageData(
      icon: Icons.map_rounded,
      color: GlowColors.cyan,
      title: 'Pick a path',
      body:
          'Every learning branch has its own colour.\nFollow the lessons at your own pace.',
    ),
    _PageData(
      icon: Icons.sports_esports_rounded,
      color: GlowColors.pink,
      title: 'Play the quizzes',
      body:
          'Beat the timer, keep your hearts\nand chain answers for streak bonus points.',
    ),
    _PageData(
      icon: Icons.emoji_events_rounded,
      color: GlowColors.gold,
      title: 'Level up',
      body:
          'Earn XP, keep a daily streak,\nunlock achievements and become a Master.',
    ),
  ];

  Future<void> _finish() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(seenOnboardingKey, true);
    if (mounted) Navigator.of(context).pop();
  }

  void _next() {
    HapticFeedback.selectionClick();
    if (_page < _pages.length - 1) {
      _controller.nextPage(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOut,
      );
    } else {
      _finish();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isLast = _page == _pages.length - 1;
    final color = _pages[_page].color;

    return Scaffold(
      body: GlowBackground(
        accent: color,
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 12, 10, 0),
                child: Row(
                  children: [
                    const IconTile(
                      icon: Icons.school_rounded,
                      color: GlowColors.glow,
                      filled: true,
                      size: 40,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        appConfigService.config.appName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GlowText.title(size: 17),
                      ),
                    ),
                    TextButton(onPressed: _finish, child: const Text('Skip')),
                  ],
                ),
              ),
              Expanded(
                child: PageView.builder(
                  controller: _controller,
                  onPageChanged: (i) => setState(() => _page = i),
                  itemCount: _pages.length,
                  itemBuilder: (_, i) => _PageContent(data: _pages[i]),
                ),
              ),
              _DotIndicator(count: _pages.length, current: _page, color: color),
              const SizedBox(height: 24),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: GlowButton(
                  label: isLast ? 'Start playing' : 'Next',
                  icon: isLast
                      ? Icons.rocket_launch_rounded
                      : Icons.arrow_forward_rounded,
                  onPressed: _next,
                ),
              ),
              const SizedBox(height: 28),
            ],
          ),
        ),
      ),
    );
  }
}

class _PageData {
  final IconData icon;
  final Color color;
  final String title;
  final String body;
  const _PageData({
    required this.icon,
    required this.color,
    required this.title,
    required this.body,
  });
}

class _PageContent extends StatelessWidget {
  const _PageContent({required this.data});
  final _PageData data;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 28),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.6, end: 1),
            duration: const Duration(milliseconds: 700),
            curve: Curves.elasticOut,
            builder: (context, s, child) =>
                Transform.scale(scale: s, child: child),
            child: GlowRing(
              value: 1,
              color: data.color,
              size: 170,
              stroke: 6,
              child: IconTile(
                icon: data.icon,
                color: data.color,
                size: 110,
                filled: true,
              ),
            ),
          ),
          const SizedBox(height: 40),
          Text(
            data.title,
            style: GlowText.display(size: 32),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 14),
          GlassCard(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
            child: Text(
              data.body,
              style: GlowText.body(
                size: 15,
                weight: FontWeight.w500,
                color: GlowColors.mistMuted,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}

class _DotIndicator extends StatelessWidget {
  const _DotIndicator({
    required this.count,
    required this.current,
    required this.color,
  });

  final int count;
  final int current;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(count, (i) {
        final active = i == current;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: active ? 28 : 8,
          height: 8,
          decoration: BoxDecoration(
            color: active ? color : GlowColors.mistFaint.withValues(alpha: 0.5),
            borderRadius: BorderRadius.circular(4),
            boxShadow: active
                ? [BoxShadow(color: color.withValues(alpha: 0.6), blurRadius: 10)]
                : null,
          ),
        );
      }),
    );
  }
}

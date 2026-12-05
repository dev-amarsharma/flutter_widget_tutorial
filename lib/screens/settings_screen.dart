import 'package:flutter/material.dart';

import '../services/app_share_service.dart';
import '../services/premium_access.dart';
import '../services/purchase_service.dart';
import '../theme/glow_theme.dart';
import '../widgets/glow_widgets.dart';
import '../widgets/pro_widgets.dart';
import 'paywall_screen.dart';

/// Pro status, purchases, sharing and progress reset.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key, required this.onResetProgress});

  /// Asks for confirmation and clears progress. Returns true when cleared.
  final Future<bool> Function() onResetProgress;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _restoring = false;

  @override
  void initState() {
    super.initState();
    purchaseService.isPro.addListener(_refresh);
  }

  @override
  void dispose() {
    purchaseService.isPro.removeListener(_refresh);
    super.dispose();
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  Future<void> _restore() async {
    setState(() => _restoring = true);
    final found = await purchaseService.restorePurchases();
    if (!mounted) return;
    setState(() => _restoring = false);
    showGlowToast(
      context,
      message: switch (found) {
        true => 'Pro restored. Welcome back!',
        false => 'No active Pro purchase found on this Google account.',
        null => 'Could not reach Google Play. Try again later.',
      },
      icon:
          found == true
              ? Icons.workspace_premium_rounded
              : Icons.info_outline_rounded,
      color: found == true ? GlowColors.gold : GlowColors.orange,
    );
  }

  String get _proSubtitle {
    if (!purchaseService.isPro.value) {
      return 'Unlock ${premiumAccess.proLessonCount} more lessons, no ads';
    }
    return switch (purchaseService.activePlan) {
      ProPlan.lifetime => 'Lifetime · thank you!',
      ProPlan.yearly => 'Yearly plan',
      ProPlan.monthly => 'Monthly plan',
      ProPlan.dayPass =>
        purchaseService.passUntil == null
            ? 'Day pass'
            : 'Day pass · until ${formatPassEnd(purchaseService.passUntil!)}',
      null => 'Active',
    };
  }

  @override
  Widget build(BuildContext context) {
    final isPro = purchaseService.isPro.value;
    return Scaffold(
      body: GlowBackground(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 28),
            children: [
              Row(
                children: [
                  GlowIconButton(
                    icon: Icons.chevron_left_rounded,
                    tooltip: 'Back',
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                  const SizedBox(width: 14),
                  Text('Settings', style: GlowText.title(size: 22)),
                ],
              ),
              const SizedBox(height: 22),
              if (premiumAccess.enabled) ...[
                const SectionLabel('Pro'),
                _SettingsRow(
                  key: const ValueKey('settings-pro'),
                  icon: Icons.workspace_premium_rounded,
                  color: GlowColors.gold,
                  title: isPro ? "You're Pro" : 'Go Pro',
                  subtitle: _proSubtitle,
                  trailing: isPro ? null : const ProBadge(),
                  onTap: () async {
                    await showPaywall(context);
                    _refresh();
                  },
                ),
                const SizedBox(height: 10),
                _SettingsRow(
                  icon: Icons.restore_rounded,
                  color: GlowColors.cyan,
                  title: 'Restore purchases',
                  subtitle:
                      _restoring
                          ? 'Checking Google Play…'
                          : 'Bought Pro on another device? Get it back here.',
                  onTap: _restoring ? null : _restore,
                ),
                const SizedBox(height: 22),
              ],
              const SectionLabel('App'),
              _SettingsRow(
                icon: Icons.ios_share_rounded,
                color: GlowColors.glow,
                title: 'Share the app',
                subtitle: 'Invite a friend to learn Flutter',
                onTap: () => appShareService.shareApp(context),
              ),
              const SizedBox(height: 10),
              _SettingsRow(
                icon: Icons.restart_alt_rounded,
                color: GlowColors.pink,
                title: 'Reset progress',
                subtitle: 'Clear lessons, XP, level and streak',
                onTap: () async {
                  final cleared = await widget.onResetProgress();
                  if (cleared && context.mounted) {
                    showGlowToast(
                      context,
                      message: 'Progress cleared. A fresh start!',
                      icon: Icons.restart_alt_rounded,
                      color: GlowColors.pink,
                    );
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SettingsRow extends StatelessWidget {
  const _SettingsRow({
    super.key,
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    this.trailing,
    this.onTap,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
      onTap: onTap,
      child: Row(
        children: [
          IconTile(icon: icon, color: color, size: 40),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GlowText.body(size: 15, weight: FontWeight.w800),
                ),
                Text(subtitle, style: GlowText.caption(size: 12.5)),
              ],
            ),
          ),
          if (trailing != null) ...[const SizedBox(width: 8), trailing!],
          const Icon(Icons.chevron_right_rounded, color: GlowColors.mistMuted),
        ],
      ),
    );
  }
}

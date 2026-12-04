import 'dart:async';
import 'dart:ui';

import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import 'models/app_config.dart';
import 'screens/onboarding_screen.dart';
import 'screens/paywall_screen.dart';
import 'screens/performance_screen.dart';
import 'screens/splash_screen.dart';
import 'services/achievement_service.dart';
import 'services/analytics_service.dart';
import 'services/app_config_service.dart';
import 'services/app_open_ad_service.dart';
import 'services/app_share_service.dart';
import 'services/daily_challenge_service.dart';
import 'services/interstitial_ad_service.dart';
import 'services/notification_service.dart';
import 'services/performance_service.dart';
import 'services/premium_access.dart';
import 'services/purchase_service.dart';
import 'theme/glow_theme.dart';
import 'widget_catalog_page.dart';
import 'widget_preview_page.dart';
import 'widgets/banner_ad_widget.dart';
import 'widgets/custom_dialog.dart';
import 'widgets/glow_widgets.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Lock the app to portrait orientation only.
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      statusBarBrightness: Brightness.dark,
      systemNavigationBarColor: GlowColors.deepNight,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  runApp(const BootApp());
}

/// Everything the app needs before the home screen can show. Runs behind
/// the animated splash.
Future<void> bootstrap() async {
  await performanceService.init();
  await achievementService.init();
  await dailyChallengeService.init();
  await appConfigService.loadConfig();
  await purchaseService.init();
  await premiumAccess.init();

  try {
    await Firebase.initializeApp();
    analyticsService.init(FirebaseAnalytics.instance);
    await notificationService.init();
    FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterFatalError;
    PlatformDispatcher.instance.onError = (error, stack) {
      FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
      return true;
    };
  } catch (_) {
    // Firebase not configured yet — analytics, notifications, and crash reporting will be silently skipped.
  }

  // Ads load over the network, so they start in the background instead of
  // holding the splash.
  unawaited(_initAds());
}

Future<void> _initAds() async {
  try {
    await MobileAds.instance.initialize();
    MobileAds.instance.updateRequestConfiguration(
      RequestConfiguration(testDeviceIds: ['B4B7D2919335B10A2648BC0F5DF2296C']),
    );
    await interstitialAdService.loadInterstitialAd();
    // Pre-load the App Open ad so it is ready on first resume.
    appOpenAdService.loadAd();
  } catch (_) {
    // Ads are optional; the app works without them.
  }
}

/// Shows the splash while [bootstrap] runs, then fades into the app.
class BootApp extends StatefulWidget {
  const BootApp({super.key});

  @override
  State<BootApp> createState() => _BootAppState();
}

class _BootAppState extends State<BootApp> {
  bool _ready = false;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 450),
      child: _ready
          ? const MyApp()
          : MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: GlowTheme.build(),
              home: SplashScreen(
                boot: bootstrap,
                onReady: () => setState(() => _ready = true),
              ),
            ),
    );
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final AppConfig config = appConfigService.config;
    final theme = GlowTheme.build();

    return MaterialApp(
      title: config.materialAppTitle,
      debugShowCheckedModeBanner: false,
      // The glow look is dark-only, like a game UI.
      themeMode: ThemeMode.dark,
      theme: theme,
      darkTheme: theme,
      home: MyHomePage(title: config.catalogTitle),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> with WidgetsBindingObserver {
  // Bumped to rebuild the catalog after progress changes elsewhere.
  int _catalogVersion = 0;

  void _refresh() {
    if (mounted) setState(() => _catalogVersion++);
  }

  Future<void> _openPerformance() async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const PerformanceScreen()),
    );
    _refresh();
  }

  Future<void> _showNotificationSheet() async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const _NotificationSettingsSheet(),
    );
    _refresh();
  }

  Future<void> _showRemoveAdsSheet() async {
    await showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) => _SheetFrame(
        children: [
          const IconTile(
            icon: Icons.block_rounded,
            color: GlowColors.orange,
            size: 64,
            filled: true,
          ),
          const SizedBox(height: 14),
          Text('Remove all ads', style: GlowText.title()),
          const SizedBox(height: 6),
          Text(
            'Enjoy an ad-free experience with a one-time purchase. '
            'No subscriptions, no renewals.',
            textAlign: TextAlign.center,
            style: GlowText.caption(size: 14),
          ),
          const SizedBox(height: 22),
          GlowButton(
            label: 'Remove ads',
            icon: Icons.workspace_premium_rounded,
            onPressed: () async {
              Navigator.of(sheetContext).pop();
              final ok = await purchaseService.buyRemoveAds();
              if (!ok && mounted) {
                showGlowToast(
                  context,
                  message: 'Purchase unavailable. Please try again later.',
                  icon: Icons.error_outline_rounded,
                  color: GlowColors.pink,
                );
              }
            },
          ),
          const SizedBox(height: 10),
          GhostButton(
            label: 'Restore purchase',
            icon: Icons.restore_rounded,
            onPressed: () async {
              Navigator.of(sheetContext).pop();
              await purchaseService.restorePurchases();
            },
          ),
        ],
      ),
    );
  }

  Future<void> _clearAllProgress() async {
    await performanceService.clearAll();
    await achievementService.clearAll();
    await dailyChallengeService.clearAll();
    _refresh();
  }

  Future<void> _confirmAndClearHistory() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => CustomDialog(
        title: 'Reset progress?',
        message:
            'This clears your XP, streak, achievements, saved lessons and quiz '
            'scores. This action cannot be undone.',
        icon: Icons.delete_forever_rounded,
        iconColor: GlowColors.pink,
        primaryButtonText: 'Reset',
        onPrimaryPressed: () => Navigator.of(dialogContext).pop(true),
        secondaryButtonText: 'Cancel',
        onSecondaryPressed: () => Navigator.of(dialogContext).pop(false),
      ),
    );
    if (confirm == true) {
      await _clearAllProgress();
      if (mounted) {
        showGlowToast(
          context,
          message: 'Progress reset. Fresh start!',
          icon: Icons.refresh_rounded,
          color: GlowColors.cyan,
        );
      }
    }
  }

  Future<void> _showSettingsSheet() async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) {
        void close() => Navigator.of(sheetContext).pop();
        final reminderOn = notificationService.isDailyReminderEnabled;
        return _SheetFrame(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Settings', style: GlowText.display(size: 28)),
            const SizedBox(height: 18),
            if (premiumAccess.enabled)
              _SettingsRow(
                icon: Icons.workspace_premium_rounded,
                color: GlowColors.gold,
                title: purchaseService.hasLastingPro
                    ? 'Pro is active'
                    : purchaseService.passUntil != null
                        ? 'Day pass active'
                        : 'Go Pro',
                subtitle: purchaseService.hasLastingPro
                    ? 'Manage your plan'
                    : purchaseService.passUntil != null
                        ? 'Until ${formatPassEnd(purchaseService.passUntil!)}'
                        : 'Try a day pass, or unlock everything',
                onTap: () {
                  close();
                  showPaywall(context);
                },
              ),
            _SettingsRow(
              icon: Icons.insights_rounded,
              color: GlowColors.cyan,
              title: 'My progress',
              subtitle: 'Level, XP and achievements',
              onTap: () {
                close();
                _openPerformance();
              },
            ),
            _SettingsRow(
              icon: reminderOn
                  ? Icons.notifications_active_rounded
                  : Icons.notifications_none_rounded,
              color: GlowColors.violet,
              title: 'Daily reminder',
              subtitle: 'Keep your streak alive',
              trailing: GlowPill(
                text: reminderOn
                    ? _formatTime(
                        notificationService.reminderHour,
                        notificationService.reminderMinute,
                      )
                    : 'Off',
                color: reminderOn ? GlowColors.glow : GlowColors.mistFaint,
              ),
              onTap: () {
                close();
                _showNotificationSheet();
              },
            ),
            if (!purchaseService.adsRemoved.value)
              _SettingsRow(
                icon: Icons.block_rounded,
                color: GlowColors.orange,
                title: 'Remove ads',
                subtitle: 'One-time purchase',
                onTap: () {
                  close();
                  _showRemoveAdsSheet();
                },
              ),
            _SettingsRow(
              icon: Icons.share_rounded,
              color: GlowColors.lime,
              title: 'Share app',
              subtitle: 'Learn together with friends',
              onTap: () {
                close();
                appShareService.shareApp(context);
              },
            ),
            _SettingsRow(
              icon: Icons.apps_rounded,
              color: GlowColors.gold,
              title: 'More apps',
              subtitle: 'Other learning apps',
              onTap: () {
                close();
                launchUrl(
                  Uri.parse('https://mantraandsloka.web.app/'),
                  mode: LaunchMode.externalApplication,
                );
              },
            ),
            _SettingsRow(
              icon: Icons.delete_outline_rounded,
              color: GlowColors.pink,
              title: 'Reset progress',
              subtitle: 'Start again from zero',
              onTap: () {
                close();
                _confirmAndClearHistory();
              },
            ),
          ],
        );
      },
    );
  }

  Future<bool> _confirmExit() async {
    final shouldExit = await showDialog<bool>(
      context: context,
      builder: (context) => CustomDialog(
        title: 'Leaving already?',
        message: performanceService.streakCount > 0
            ? 'Your ${performanceService.streakCount}-day streak will be '
                'waiting. See you tomorrow!'
            : 'Are you sure you want to close ${widget.title}?',
        icon: Icons.local_fire_department_rounded,
        iconColor: GlowColors.orange,
        primaryButtonText: 'Exit',
        onPrimaryPressed: () => Navigator.of(context).pop(true),
        secondaryButtonText: 'Stay',
        onSecondaryPressed: () => Navigator.of(context).pop(false),
      ),
    );
    return shouldExit ?? false;
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    purchaseService.isPro.addListener(_refresh);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final prefs = await SharedPreferences.getInstance();
      final seen = prefs.getBool(seenOnboardingKey) ?? false;
      if (!seen && mounted) {
        final nav = Navigator.of(context);
        await nav.push(
          MaterialPageRoute(
            fullscreenDialog: true,
            builder: (_) => const OnboardingScreen(),
          ),
        );
      }
      if (mounted) appOpenAdService.showAdIfAvailable();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    purchaseService.isPro.removeListener(_refresh);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      appOpenAdService.showAdIfAvailable();
      // Picks up renewals, cancellations and refunds made outside the app.
      purchaseService.refreshEntitlements();
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        if (await _confirmExit()) {
          SystemNavigator.pop();
        }
      },
      child: Scaffold(
        bottomNavigationBar: const SafeArea(
          top: false,
          child: BannerAdWidget(),
        ),
        body: GlowBackground(
          child: WidgetCatalogPage(
            key: ValueKey(_catalogVersion),
            onOpenSettings: _showSettingsSheet,
            onOpenPerformance: _openPerformance,
            onOpenWidget: (item, accent) async {
              await interstitialAdService.handleWidgetPageNavigation();
              if (!context.mounted) return;
              await Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => WidgetPreviewPage(
                    assetPath: item.assetPath,
                    quizAssetPath: item.quizAssetPath,
                    topicId: item.topicId,
                    title: item.name,
                    accent: accent,
                    onMarkAsRead: (path, {topicId}) async {
                      await performanceService.markAsRead(
                        path,
                        topicId: topicId,
                      );
                    },
                  ),
                ),
              );
              _refresh();
            },
            onClear: _clearAllProgress,
          ),
        ),
      ),
    );
  }
}

String _formatTime(int hour, int minute) {
  final h = hour % 12 == 0 ? 12 : hour % 12;
  final m = minute.toString().padLeft(2, '0');
  final period = hour < 12 ? 'AM' : 'PM';
  return '$h:$m $period';
}

/// Glass bottom-sheet body with a grab handle.
class _SheetFrame extends StatelessWidget {
  final List<Widget> children;
  final CrossAxisAlignment crossAxisAlignment;

  const _SheetFrame({
    required this.children,
    this.crossAxisAlignment = CrossAxisAlignment.center,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(22, 12, 22, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: crossAxisAlignment,
          children: [
            Center(
              child: Container(
                width: 44,
                height: 5,
                decoration: BoxDecoration(
                  color: GlowColors.mistFaint,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            const SizedBox(height: 18),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _SettingsRow extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final Widget? trailing;
  final VoidCallback onTap;

  const _SettingsRow({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: GlassCard(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        radius: 20,
        onTap: onTap,
        child: Row(
          children: [
            IconTile(icon: icon, color: color, size: 42),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: GlowText.body(weight: FontWeight.w700)),
                  const SizedBox(height: 2),
                  Text(subtitle, style: GlowText.caption()),
                ],
              ),
            ),
            trailing ??
                const Icon(
                  Icons.chevron_right_rounded,
                  color: GlowColors.mistFaint,
                ),
          ],
        ),
      ),
    );
  }
}

class _NotificationSettingsSheet extends StatefulWidget {
  const _NotificationSettingsSheet();

  @override
  State<_NotificationSettingsSheet> createState() =>
      _NotificationSettingsSheetState();
}

class _NotificationSettingsSheetState
    extends State<_NotificationSettingsSheet> {
  late bool _enabled;
  late int _hour;
  late int _minute;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _enabled = notificationService.isDailyReminderEnabled;
    _hour = notificationService.reminderHour;
    _minute = notificationService.reminderMinute;
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    await notificationService.setDailyReminder(
      enabled: _enabled,
      hour: _hour,
      minute: _minute,
    );
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: _hour, minute: _minute),
    );
    if (picked != null) {
      setState(() {
        _hour = picked.hour;
        _minute = picked.minute;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return _SheetFrame(
      children: [
        const IconTile(
          icon: Icons.notifications_active_rounded,
          color: GlowColors.violet,
          size: 64,
          filled: true,
        ),
        const SizedBox(height: 14),
        Text('Daily reminder', style: GlowText.title()),
        const SizedBox(height: 6),
        Text(
          'Get a daily nudge to keep your learning streak going.',
          textAlign: TextAlign.center,
          style: GlowText.caption(size: 14),
        ),
        const SizedBox(height: 20),
        GlassCard(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          radius: 20,
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Enable daily reminder',
                      style: GlowText.body(weight: FontWeight.w700),
                    ),
                  ),
                  Switch(
                    value: _enabled,
                    onChanged: (value) => setState(() => _enabled = value),
                  ),
                ],
              ),
              AnimatedSize(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                child: !_enabled
                    ? const SizedBox(width: double.infinity)
                    : Padding(
                        padding: const EdgeInsets.only(top: 4, bottom: 8),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Reminder time',
                                style: GlowText.body(weight: FontWeight.w700),
                              ),
                            ),
                            Pressable(
                              onTap: _pickTime,
                              child: GlowPill(
                                text: _formatTime(_hour, _minute),
                                color: GlowColors.glow,
                                icon: Icons.schedule_rounded,
                              ),
                            ),
                          ],
                        ),
                      ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        GlowButton(
          label: _saving ? 'Saving…' : 'Save',
          icon: Icons.check_rounded,
          onPressed: _saving ? null : _save,
        ),
      ],
    );
  }
}

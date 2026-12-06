import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'screens/performance_screen.dart';
import 'screens/splash_screen.dart';
import 'services/app_config_service.dart';
import 'services/interstitial_ad_service.dart';
import 'services/performance_service.dart';
import 'services/premium_access.dart';
import 'services/purchase_service.dart';
import 'widget_catalog_page.dart';
import 'theme/glow_theme.dart';
import 'widget_preview_page.dart';
import 'widgets/banner_ad_widget.dart';
import 'widgets/custom_dialog.dart';
import 'widgets/glow_widgets.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // Dark, edge-to-edge system bars to match the violet-nebula theme.
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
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
  await appConfigService.loadConfig();
  // Purchases first, so ads already know whether the user has Pro.
  await purchaseService.init();
  await premiumAccess.init();
  _reportContentProblems();

  // Ads load over the network, so they start in the background instead of
  // holding the splash.
  unawaited(_initAds());
}

Future<void> _initAds() async {
  try {
    await MobileAds.instance.initialize();
    // Configure test device IDs for testing
    MobileAds.instance.updateRequestConfiguration(
      RequestConfiguration(testDeviceIds: ['B4B7D2919335B10A2648BC0F5DF2296C']),
    );
    // Preload the interstitial (skipped for Pro and Remove-ads users).
    await interstitialAdService.loadInterstitialAd();
  } catch (e) {
    // Ads are optional; the app works without them.
    debugPrint('Ads could not start: $e');
  }
}

/// Logs free preview lessons that cannot open without Pro because one of
/// their prerequisites is a Pro lesson. Fix these in topics_manifest.json.
void _reportContentProblems() {
  premiumAccess.previewsBlockedByPro.forEach((preview, proPrerequisites) {
    debugPrint(
      'Free preview "$preview" needs Pro lesson(s) first: '
      '${proPrerequisites.join(', ')}',
    );
  });
}

/// Shows the splash while [bootstrap] runs, then fades into the app.
class BootApp extends StatefulWidget {
  const BootApp({super.key, this.boot = bootstrap});

  final Future<void> Function() boot;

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
                boot: widget.boot,
                onReady: () => setState(() => _ready = true),
              ),
            ),
    );
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Learning Catalog',
      debugShowCheckedModeBanner: false,
      theme: GlowTheme.build(),
      darkTheme: GlowTheme.build(),
      themeMode: ThemeMode.dark,
      home: const MyHomePage(title: 'Flutter Learning Catalog'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});
  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  XpGain? _markAsRead(String path, {String? topicId}) {
    final gain = performanceService.markAsRead(path, topicId: topicId);
    if (mounted) setState(() {});
    return gain;
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final shouldExit = await showDialog<bool>(
          context: context,
          builder: (context) => CustomDialog(
            title: 'Leaving already?',
            message: performanceService.activeToday
                ? 'Your streak is safe for today. See you tomorrow!'
                : 'Finish one lesson today to keep your streak glowing.',
            icon: Icons.nightlight_round,
            iconColor: GlowColors.violet,
            primaryButtonText: 'Stay',
            onPrimaryPressed: () => Navigator.of(context).pop(false),
            secondaryButtonText: 'Exit',
            onSecondaryPressed: () => Navigator.of(context).pop(true),
          ),
        );
        if (shouldExit == true) {
          await SystemNavigator.pop();
        }
      },
      child: Scaffold(
        bottomNavigationBar: const SafeArea(
          top: false,
          child: BannerAdWidget(),
        ),
        body: GlowBackground(
          child: WidgetCatalogPage(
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
                    onMarkAsRead: _markAsRead,
                  ),
                ),
              );
              if (mounted) setState(() {});
            },
            onOpenPerformance: () async {
              await Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const PerformanceScreen(),
                ),
              );
              if (mounted) setState(() {});
            },
            onClear: () async {
              await performanceService.clearAll();
              setState(() {});
            },
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'screens/performance_screen.dart';
import 'services/interstitial_ad_service.dart';
import 'services/performance_service.dart';
import 'widget_catalog_page.dart';
import 'theme/glow_theme.dart';
import 'widget_preview_page.dart';
import 'widgets/banner_ad_widget.dart';
import 'widgets/custom_dialog.dart';
import 'widgets/glow_widgets.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Dark, edge-to-edge system bars to match the night-forest theme.
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: GlowColors.deepNight,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  // Initialize Performance Service
  await performanceService.init();

  // Initialize Mobile Ads SDK
  await MobileAds.instance.initialize();
  
  // Configure test device IDs for testing
  final RequestConfiguration requestConfiguration = RequestConfiguration(
    testDeviceIds: ['B4B7D2919335B10A2648BC0F5DF2296C'],
  );
  MobileAds.instance.updateRequestConfiguration(requestConfiguration);
  
  // Initialize and preload interstitial ad
  await interstitialAdService.loadInterstitialAd();
  
  runApp(const MyApp());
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

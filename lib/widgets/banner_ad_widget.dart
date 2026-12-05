import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import '../services/banner_ad_service.dart';
import '../services/purchase_service.dart';

/// Reusable widget that displays a banner ad at the bottom of the screen.
/// Shows nothing (and loads nothing) for Pro, day-pass or Remove-ads users.
class BannerAdWidget extends StatefulWidget {
  const BannerAdWidget({super.key});

  @override
  State<BannerAdWidget> createState() => _BannerAdWidgetState();
}

class _BannerAdWidgetState extends State<BannerAdWidget>
    with WidgetsBindingObserver {
  BannerAd? _bannerAd;
  bool _isAdLoaded = false;
  bool _isAdError = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    purchaseService.adsRemoved.addListener(_onAdsRemovedChanged);
    _loadBannerAd();
  }

  void _onAdsRemovedChanged() {
    if (purchaseService.adsRemoved.value) {
      _bannerAd?.dispose();
      _bannerAd = null;
      _isAdLoaded = false;
    } else if (_bannerAd == null) {
      _isAdError = false;
      _loadBannerAd();
    }
    if (mounted) setState(() {});
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    if (state == AppLifecycleState.paused) {
      // The ad is gone after this, so load a fresh one on resume.
      _bannerAd?.dispose();
      _bannerAd = null;
      _isAdLoaded = false;
    } else if (state == AppLifecycleState.resumed) {
      if (_bannerAd == null && !_isAdError) {
        _loadBannerAd();
        if (mounted) setState(() {});
      }
    }
  }

  void _loadBannerAd() {
    if (purchaseService.adsRemoved.value) return;
    _bannerAd = BannerAdService.createStandardBanner(
      onAdLoaded: (ad) {
        if (!mounted) return;
        setState(() {
          _isAdLoaded = true;
          _isAdError = false;
        });
      },
      onAdFailedToLoad: (ad, error) {
        if (!mounted) return;
        setState(() {
          _isAdLoaded = false;
          _isAdError = true;
        });
        print('Banner ad failed to load: ${error.message}');
      },
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    purchaseService.adsRemoved.removeListener(_onAdsRemovedChanged);
    _bannerAd?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (purchaseService.adsRemoved.value) {
      return const SizedBox.shrink();
    }

    if (_isAdError) {
      // Don't show anything if ad failed to load
      return const SizedBox.shrink();
    }

    if (!_isAdLoaded) {
      // Show loading placeholder or nothing
      return const SizedBox(
        height: 50,
        child: Center(
          child: SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
      );
    }

    if (_bannerAd == null) {
      return const SizedBox.shrink();
    }

    return Container(
      alignment: Alignment.center,
      width: _bannerAd!.size.width.toDouble(),
      height: _bannerAd!.size.height.toDouble(),
      child: AdWidget(ad: _bannerAd!),
    );
  }
}

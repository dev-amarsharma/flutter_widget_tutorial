/// App-wide settings from assets/app_config.json.
class AppConfig {
  final String appName;
  final String playStoreUrl;
  final PremiumConfig premium;

  const AppConfig({
    this.appName = 'Flutter Learning Catalog',
    this.playStoreUrl = '',
    this.premium = const PremiumConfig(),
  });

  factory AppConfig.fromJson(Map<String, dynamic> json) {
    const d = AppConfig();
    return AppConfig(
      appName: json['appName'] as String? ?? d.appName,
      playStoreUrl: json['playStoreUrl'] as String? ?? d.playStoreUrl,
      premium: PremiumConfig.fromJson(
        json['premium'] as Map<String, dynamic>? ?? const {},
      ),
    );
  }

  /// Package name taken from the Play Store link, e.g. for the
  /// "Manage subscription" deep link.
  String? get packageName => Uri.tryParse(playStoreUrl)?.queryParameters['id'];
}

/// In-app purchase plans and which content they unlock.
///
/// Product IDs must match the products in Google Play Console
/// (see docs/play_console_pro_plans.md).
class PremiumConfig {
  /// When false, nothing is locked and the Pro screens are hidden.
  final bool enabled;
  final String monthlyProductId;
  final String yearlyProductId;
  final String lifetimeProductId;

  /// One-time purchase that unlocks Pro for [dayPassHours]. The app
  /// consumes it, so it can be bought again.
  final String dayPassProductId;
  final int dayPassHours;

  /// One-time purchase that only removes ads (does not unlock Pro).
  final String removeAdsProductId;

  /// Tracks everyone can study. All other tracks need Pro.
  final List<String> freeTrackIds;

  /// How many lessons at the start of each Pro track stay free as a preview.
  final int freePreviewLessonsPerTrack;

  /// Reserved for a code playground. This app has none yet.
  final bool lockCodePlayground;
  final String manageSubscriptionsUrl;
  final String privacyPolicyUrl;
  final String termsUrl;

  const PremiumConfig({
    this.enabled = false,
    this.monthlyProductId = 'pro_monthly',
    this.yearlyProductId = 'pro_yearly',
    this.lifetimeProductId = 'pro_lifetime',
    this.dayPassProductId = 'pro_day_pass',
    this.dayPassHours = 24,
    this.removeAdsProductId = 'remove_ads',
    this.freeTrackIds = const [],
    this.freePreviewLessonsPerTrack = 1,
    this.lockCodePlayground = false,
    this.manageSubscriptionsUrl =
        'https://play.google.com/store/account/subscriptions',
    this.privacyPolicyUrl = '',
    this.termsUrl = '',
  });

  factory PremiumConfig.fromJson(Map<String, dynamic> json) {
    const d = PremiumConfig();
    return PremiumConfig(
      enabled: json['enabled'] as bool? ?? d.enabled,
      monthlyProductId:
          json['monthlyProductId'] as String? ?? d.monthlyProductId,
      yearlyProductId: json['yearlyProductId'] as String? ?? d.yearlyProductId,
      lifetimeProductId:
          json['lifetimeProductId'] as String? ?? d.lifetimeProductId,
      dayPassProductId:
          json['dayPassProductId'] as String? ?? d.dayPassProductId,
      dayPassHours: json['dayPassHours'] as int? ?? d.dayPassHours,
      removeAdsProductId:
          json['removeAdsProductId'] as String? ?? d.removeAdsProductId,
      freeTrackIds: List<String>.from(
        json['freeTrackIds'] as List<dynamic>? ?? const <String>[],
      ),
      freePreviewLessonsPerTrack:
          json['freePreviewLessonsPerTrack'] as int? ??
          d.freePreviewLessonsPerTrack,
      lockCodePlayground:
          json['lockCodePlayground'] as bool? ?? d.lockCodePlayground,
      manageSubscriptionsUrl:
          json['manageSubscriptionsUrl'] as String? ?? d.manageSubscriptionsUrl,
      privacyPolicyUrl:
          json['privacyPolicyUrl'] as String? ?? d.privacyPolicyUrl,
      termsUrl: json['termsUrl'] as String? ?? d.termsUrl,
    );
  }

  /// Products that grant Pro for as long as they are owned. The day pass
  /// is not one of them: it grants Pro for a fixed time.
  Set<String> get proProductIds => {
    monthlyProductId,
    yearlyProductId,
    lifetimeProductId,
  };
}

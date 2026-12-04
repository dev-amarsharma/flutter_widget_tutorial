import 'package:flutter/material.dart';

class AppConfig {
  final String appName;
  final String materialAppTitle;
  final String catalogTitle;
  final String primaryTopic;
  final String description;
  final String playStoreUrl;
  final AppFeatures features;
  final PremiumConfig premium;
  final AppThemeConfig theme;
  final AppThemeConfig darkTheme;

  const AppConfig({
    required this.appName,
    required this.materialAppTitle,
    required this.catalogTitle,
    required this.primaryTopic,
    required this.description,
    required this.playStoreUrl,
    required this.features,
    this.premium = const PremiumConfig(),
    required this.theme,
    required this.darkTheme,
  });

  factory AppConfig.fromJson(Map<String, dynamic> json) {
    return AppConfig(
      appName: json['appName'] as String? ?? 'Learning Catalog',
      materialAppTitle:
          json['materialAppTitle'] as String? ??
          json['appName'] as String? ??
          'Learning Catalog',
      catalogTitle:
          json['catalogTitle'] as String? ??
          json['appName'] as String? ??
          'Learning Catalog',
      primaryTopic: json['primaryTopic'] as String? ?? 'Programming',
      description:
          json['description'] as String? ??
          'Learn with lessons, quizzes, and progress tracking.',
      playStoreUrl: json['playStoreUrl'] as String? ?? '',
      features: AppFeatures.fromJson(
        json['features'] as Map<String, dynamic>? ?? const {},
      ),
      premium: PremiumConfig.fromJson(
        json['premium'] as Map<String, dynamic>? ?? const {},
      ),
      theme: AppThemeConfig.fromJson(
        json['theme'] as Map<String, dynamic>? ?? const {},
      ),
      darkTheme: AppThemeConfig.fromJsonDark(
        json['darkTheme'] as Map<String, dynamic>? ?? const {},
      ),
    );
  }
}

class AppFeatures {
  final bool enableLegacyCatalogFallback;

  const AppFeatures({
    required this.enableLegacyCatalogFallback,
  });

  factory AppFeatures.fromJson(Map<String, dynamic> json) {
    return AppFeatures(
      enableLegacyCatalogFallback:
          json['enableLegacyCatalogFallback'] as bool? ?? false,
    );
  }
}

/// In-app purchase plans and which content they unlock.
///
/// Product IDs must match the products created in Google Play Console
/// (see docs/in_app_purchases.md).
class PremiumConfig {
  /// When false, nothing is locked and the Pro screens are hidden.
  final bool enabled;
  final String monthlyProductId;
  final String yearlyProductId;
  final String lifetimeProductId;

  /// One-time purchase that unlocks Pro for [dayPassHours], so people can
  /// try everything before committing to a plan. Can be bought again.
  final String dayPassProductId;
  final int dayPassHours;

  /// Older one-time purchase that only removes ads.
  final String removeAdsProductId;

  /// Tracks everyone can study. All other tracks need Pro.
  final List<String> freeTrackIds;

  /// How many lessons at the start of each Pro track stay free as a preview.
  final int freePreviewLessonsPerTrack;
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
      manageSubscriptionsUrl: json['manageSubscriptionsUrl'] as String? ??
          d.manageSubscriptionsUrl,
      privacyPolicyUrl:
          json['privacyPolicyUrl'] as String? ?? d.privacyPolicyUrl,
      termsUrl: json['termsUrl'] as String? ?? d.termsUrl,
    );
  }

  /// Products that grant Pro for as long as they are owned. The day pass
  /// is not one of them: it grants Pro for a fixed time.
  Set<String> get proProductIds =>
      {monthlyProductId, yearlyProductId, lifetimeProductId};
}

class AppThemeConfig {
  final Color primary;
  final Color onPrimary;
  final Color secondary;
  final Color onSecondary;
  final Color background;
  final Color onBackground;
  final Color surface;
  final Color onSurface;
  final Color icon;
  final Color fabBackground;
  final Color fabForeground;

  const AppThemeConfig({
    required this.primary,
    required this.onPrimary,
    required this.secondary,
    required this.onSecondary,
    required this.background,
    required this.onBackground,
    required this.surface,
    required this.onSurface,
    required this.icon,
    required this.fabBackground,
    required this.fabForeground,
  });

  factory AppThemeConfig.fromJson(Map<String, dynamic> json) {
    return AppThemeConfig(
      primary: _parseColor(json['primary'] as String?, const Color(0xFFFF8C00)),
      onPrimary: _parseColor(json['onPrimary'] as String?, Colors.black),
      secondary: _parseColor(
        json['secondary'] as String?,
        const Color(0xFF795548),
      ),
      onSecondary: _parseColor(json['onSecondary'] as String?, Colors.white),
      background: _parseColor(json['background'] as String?, Colors.white),
      onBackground: _parseColor(json['onBackground'] as String?, Colors.black),
      surface: _parseColor(json['surface'] as String?, const Color(0xFFBDBDBD)),
      onSurface: _parseColor(json['onSurface'] as String?, Colors.black),
      icon: _parseColor(json['icon'] as String?, const Color(0xFF795548)),
      fabBackground: _parseColor(
        json['fabBackground'] as String?,
        const Color(0xFF795548),
      ),
      fabForeground: _parseColor(
        json['fabForeground'] as String?,
        Colors.white,
      ),
    );
  }

  factory AppThemeConfig.fromJsonDark(Map<String, dynamic> json) {
    return AppThemeConfig(
      primary: _parseColor(json['primary'] as String?, const Color(0xFFEA2027)),
      onPrimary: _parseColor(json['onPrimary'] as String?, Colors.white),
      secondary: _parseColor(
        json['secondary'] as String?,
        const Color(0xFFFF6B6B),
      ),
      onSecondary: _parseColor(json['onSecondary'] as String?, Colors.white),
      background: _parseColor(
        json['background'] as String?,
        const Color(0xFF121212),
      ),
      onBackground: _parseColor(
        json['onBackground'] as String?,
        const Color(0xFFF0F0F0),
      ),
      surface: _parseColor(
        json['surface'] as String?,
        const Color(0xFF1E1E1E),
      ),
      onSurface: _parseColor(
        json['onSurface'] as String?,
        const Color(0xFFF0F0F0),
      ),
      icon: _parseColor(json['icon'] as String?, const Color(0xFFFF6B6B)),
      fabBackground: _parseColor(
        json['fabBackground'] as String?,
        const Color(0xFFEA2027),
      ),
      fabForeground: _parseColor(
        json['fabForeground'] as String?,
        Colors.white,
      ),
    );
  }

  static Color _parseColor(String? hex, Color fallback) {
    if (hex == null || hex.isEmpty) {
      return fallback;
    }

    final normalized = hex.replaceFirst('#', '');
    final value = normalized.length == 6 ? 'FF$normalized' : normalized;
    return Color(int.parse(value, radix: 16));
  }
}

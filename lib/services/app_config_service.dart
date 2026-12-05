import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/app_config.dart';

/// Loads assets/app_config.json once at start-up.
///
/// Until [loadConfig] runs (or if the file is missing), [config] is the
/// built-in default, which has Pro switched off.
class AppConfigService {
  static const String _asset = 'assets/app_config.json';

  AppConfig _config = const AppConfig();

  AppConfig get config => _config;

  Future<void> loadConfig() async {
    try {
      final raw = await rootBundle.loadString(_asset);
      _config = AppConfig.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (e) {
      // ignore: avoid_print
      print('Could not load $_asset: $e');
    }
  }
}

final appConfigService = AppConfigService();

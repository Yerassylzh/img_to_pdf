import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Loads configuration from assets/env.json at startup.
class EnvConfig {
  static final EnvConfig _instance = EnvConfig._internal();
  factory EnvConfig() => _instance;
  EnvConfig._internal();

  Map<String, dynamic> _data = {};

  Future<void> load() async {
    try {
      final raw = await rootBundle.loadString('assets/env.json');
      _data = json.decode(raw) as Map<String, dynamic>;
    } catch (e) {
      debugPrint('EnvConfig: failed to load env.json — $e');
    }
  }

  String get bannerAdUnitIdAndroid =>
      _data['banner_ad_unit_id_android'] as String? ?? '';

  /// When false, no ads are loaded or displayed.
  /// Set to false in env.json for clean screenshots. Defaults to true.
  bool get adsEnabled => _data['ads_enabled'] as bool? ?? true;

  String get privacyPolicyUrl =>
      _data['privacy_policy_url'] as String? ?? '';

  String get termsOfServiceUrl =>
      _data['terms_of_service_url'] as String? ?? '';

  String get supportEmail =>
      _data['support_email'] as String? ?? '';
}

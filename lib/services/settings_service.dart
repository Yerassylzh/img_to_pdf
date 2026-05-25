import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsService {
  static final SettingsService _instance = SettingsService._internal();
  factory SettingsService() => _instance;
  SettingsService._internal();

  late SharedPreferences _prefs;
  bool _isInitialized = false;

  Future<void> init() async {
    if (_isInitialized) return;
    _prefs = await SharedPreferences.getInstance();
    _isInitialized = true;
  }

  // Preference Keys
  static const String _keyTheme = 'pref_theme';
  static const String _keyQuality = 'pref_quality';
  static const String _keyOrientation = 'pref_orientation';
  static const String _keyMargins = 'pref_margins';
  static const String _keyPortalOpt = 'pref_portal_opt';
  static const String _keySaveDirectory = 'pref_save_directory';
  static const String _keyAlwaysAskFolder = 'pref_always_ask_folder';

  ThemeMode get themeMode {
    final val = _prefs.getString(_keyTheme) ?? 'system';
    switch (val) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  String get themeModeStr => _prefs.getString(_keyTheme) ?? 'system';

  String get imageQuality => _prefs.getString(_keyQuality) ?? 'medium'; // 'low', 'medium', 'high'
  String get pageOrientation => _prefs.getString(_keyOrientation) ?? 'auto'; // 'auto', 'portrait', 'landscape'
  String get pageMargins => _prefs.getString(_keyMargins) ?? 'none'; // 'none', 'small', 'normal'
  bool get portalOptimization => _prefs.getBool(_keyPortalOpt) ?? true;
  String get saveDirectory => _prefs.getString(_keySaveDirectory) ?? '';
  bool get alwaysAskFolder => _prefs.getBool(_keyAlwaysAskFolder) ?? true;

  Future<void> setThemeMode(String mode) async {
    await _prefs.setString(_keyTheme, mode);
  }

  Future<void> setImageQuality(String quality) async {
    await _prefs.setString(_keyQuality, quality);
  }

  Future<void> setPageOrientation(String orientation) async {
    await _prefs.setString(_keyOrientation, orientation);
  }

  Future<void> setPageMargins(String margins) async {
    await _prefs.setString(_keyMargins, margins);
  }

  Future<void> setPortalOptimization(bool val) async {
    await _prefs.setBool(_keyPortalOpt, val);
  }

  Future<void> setSaveDirectory(String path) async {
    await _prefs.setString(_keySaveDirectory, path);
  }

  Future<void> setAlwaysAskFolder(bool val) async {
    await _prefs.setBool(_keyAlwaysAskFolder, val);
  }

  Future<void> resetPreferences() async {
    await _prefs.remove(_keyTheme);
    await _prefs.remove(_keyQuality);
    await _prefs.remove(_keyOrientation);
    await _prefs.remove(_keyMargins);
    await _prefs.remove(_keyPortalOpt);
    await _prefs.remove(_keySaveDirectory);
    await _prefs.remove(_keyAlwaysAskFolder);
  }
}

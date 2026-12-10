import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'progress_data.dart';

/// Local-only persistence on top of SharedPreferences.
///
/// Two JSON blobs are stored on the device. Nothing is ever synchronised
/// or sent anywhere.
class StorageService {
  StorageService(this._prefs);

  static const String progressKey = 'progress_v1';
  static const String settingsKey = 'settings_v1';

  final SharedPreferences _prefs;

  static Future<StorageService> open() async =>
      StorageService(await SharedPreferences.getInstance());

  ProgressData loadProgress() => ProgressData.fromJson(_read(progressKey));
  SettingsData loadSettings() => SettingsData.fromJson(_read(settingsKey));

  Future<void> saveProgress(ProgressData data) =>
      _prefs.setString(progressKey, jsonEncode(data.toJson()));

  Future<void> saveSettings(SettingsData data) =>
      _prefs.setString(settingsKey, jsonEncode(data.toJson()));

  Future<void> clearProgress() => _prefs.remove(progressKey);

  Object? _read(String key) {
    final raw = _prefs.getString(key);
    if (raw == null) return null;
    try {
      return jsonDecode(raw);
    } on FormatException {
      return null; // Corrupted: caller falls back to defaults.
    }
  }
}

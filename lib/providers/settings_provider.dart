import 'package:flutter/material.dart';

import '../data/repositories/storage_repository.dart';

/// User-facing app settings: theme, sound, haptics, adaptive difficulty.
class SettingsProvider extends ChangeNotifier {
  SettingsProvider(this._storage)
      : _themeMode = _decodeThemeMode(_storage.themeMode()),
        _sound = _storage.soundEnabled(),
        _haptics = _storage.hapticsEnabled(),
        _adaptive = _storage.adaptiveEnabled();

  final StorageRepository _storage;

  ThemeMode _themeMode;
  bool _sound;
  bool _haptics;
  bool _adaptive;

  ThemeMode get themeMode => _themeMode;
  bool get sound => _sound;
  bool get haptics => _haptics;
  bool get adaptive => _adaptive;

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    await _storage.setThemeMode(_encodeThemeMode(mode));
    notifyListeners();
  }

  Future<void> setSound(bool v) async {
    _sound = v;
    await _storage.setSoundEnabled(v);
    notifyListeners();
  }

  Future<void> setHaptics(bool v) async {
    _haptics = v;
    await _storage.setHapticsEnabled(v);
    notifyListeners();
  }

  Future<void> setAdaptive(bool v) async {
    _adaptive = v;
    await _storage.setAdaptiveEnabled(v);
    notifyListeners();
  }
}

ThemeMode _decodeThemeMode(String s) => switch (s) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };

String _encodeThemeMode(ThemeMode m) => switch (m) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    };

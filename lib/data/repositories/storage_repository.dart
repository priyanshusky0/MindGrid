import 'package:shared_preferences/shared_preferences.dart';

import '../models/game_stats.dart';

/// Thin facade over [SharedPreferences].
///
/// Centralising key names + serialisation here keeps providers free of
/// stringly-typed storage details and makes it easy to swap in Hive or a
/// remote backend later without touching the UI / domain layer.
class StorageRepository {
  StorageRepository(this._prefs);

  final SharedPreferences _prefs;

  static const _statsKey = 'mindgrid.stats.v1';
  static const _themeKey = 'mindgrid.theme';
  static const _soundKey = 'mindgrid.sound';
  static const _hapticsKey = 'mindgrid.haptics';
  static const _onboardingKey = 'mindgrid.onboarded';
  static const _adaptiveKey = 'mindgrid.adaptive';
  static const _skillKey = 'mindgrid.skill';

  static Future<StorageRepository> create() async {
    final prefs = await SharedPreferences.getInstance();
    return StorageRepository(prefs);
  }

  // ── Stats ──────────────────────────────────────────────────────────────

  GameStats loadStats() {
    final raw = _prefs.getString(_statsKey);
    if (raw == null) return GameStats();
    try {
      return GameStats.decode(raw);
    } catch (_) {
      // Corrupt blob — start fresh rather than crashing the user out.
      return GameStats();
    }
  }

  Future<void> saveStats(GameStats stats) async {
    await _prefs.setString(_statsKey, stats.encode());
  }

  // ── Settings ───────────────────────────────────────────────────────────

  /// 'system' | 'light' | 'dark'
  String themeMode() => _prefs.getString(_themeKey) ?? 'system';
  Future<void> setThemeMode(String mode) => _prefs.setString(_themeKey, mode);

  bool soundEnabled() => _prefs.getBool(_soundKey) ?? true;
  Future<void> setSoundEnabled(bool v) => _prefs.setBool(_soundKey, v);

  bool hapticsEnabled() => _prefs.getBool(_hapticsKey) ?? true;
  Future<void> setHapticsEnabled(bool v) => _prefs.setBool(_hapticsKey, v);

  bool adaptiveEnabled() => _prefs.getBool(_adaptiveKey) ?? true;
  Future<void> setAdaptiveEnabled(bool v) => _prefs.setBool(_adaptiveKey, v);

  bool onboardingComplete() => _prefs.getBool(_onboardingKey) ?? false;
  Future<void> setOnboardingComplete(bool v) =>
      _prefs.setBool(_onboardingKey, v);

  /// Skill score in [0, 100] — drives adaptive difficulty.
  /// Starts at 30 (Easy-ish) and is nudged after each completed game.
  double skillScore() => _prefs.getDouble(_skillKey) ?? 30.0;
  Future<void> setSkillScore(double v) =>
      _prefs.setDouble(_skillKey, v.clamp(0, 100).toDouble());
}

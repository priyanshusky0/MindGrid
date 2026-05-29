import 'package:flutter/foundation.dart';

import '../data/models/achievement.dart';
import '../data/models/difficulty.dart';
import '../data/models/game_stats.dart';
import '../data/repositories/storage_repository.dart';

/// Wraps [GameStats] persistence and exposes derived data (achievements,
/// adaptive skill score) to the UI.
///
/// Skill score (0–100) implements a simple adaptive-difficulty signal:
///  - winning at higher difficulties bumps it up faster than easy wins
///  - losses (giving up) nudge it back down
/// The home screen reads this to pre-select a recommended difficulty.
class StatsProvider extends ChangeNotifier {
  StatsProvider(this._storage)
      : _stats = _storage.loadStats(),
        _skill = _storage.skillScore();

  final StorageRepository _storage;
  GameStats _stats;
  double _skill;

  GameStats get stats => _stats;
  double get skillScore => _skill;
  List<Achievement> get achievements => computeAchievements(_stats);

  /// Recommend a difficulty given the current skill score.
  Difficulty get recommendedDifficulty {
    if (_skill >= 75) return Difficulty.expert;
    if (_skill >= 55) return Difficulty.hard;
    if (_skill >= 30) return Difficulty.medium;
    return Difficulty.easy;
  }

  Future<void> recordWin({
    required Difficulty difficulty,
    required int moves,
    required Duration elapsed,
    required int hints,
    required int score,
  }) async {
    _stats.recordWin(
      difficulty: difficulty,
      moves: moves,
      elapsed: elapsed,
      hints: hints,
      score: score,
    );
    // Adaptive bump: harder difficulties move the dial further. Hint-heavy
    // wins move it less. Numbers are deliberately gentle to avoid the
    // recommended difficulty thrashing every game.
    final hintFactor = hints == 0 ? 1.0 : (1.0 / (1 + 0.4 * hints));
    final bump = switch (difficulty) {
      Difficulty.easy => 1.5,
      Difficulty.medium => 3.0,
      Difficulty.hard => 5.5,
      Difficulty.expert => 8.0,
    };
    _skill = (_skill + bump * hintFactor).clamp(0, 100).toDouble();
    await _storage.saveStats(_stats);
    await _storage.setSkillScore(_skill);
    notifyListeners();
  }

  Future<void> recordLoss() async {
    _stats.recordLoss();
    _skill = (_skill - 1.0).clamp(0, 100).toDouble();
    await _storage.saveStats(_stats);
    await _storage.setSkillScore(_skill);
    notifyListeners();
  }

  Future<void> reset() async {
    _stats = GameStats();
    _skill = 30;
    await _storage.saveStats(_stats);
    await _storage.setSkillScore(_skill);
    notifyListeners();
  }
}

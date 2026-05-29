import 'dart:convert';

import 'difficulty.dart';

/// Aggregated stats persisted across sessions.
class GameStats {
  GameStats({
    this.gamesPlayed = 0,
    this.gamesWon = 0,
    this.bestScore = 0,
    this.bestTimeSeconds = 0,
    this.fewestMoves = 0,
    this.totalMoves = 0,
    this.totalTimeSeconds = 0,
    this.currentStreak = 0,
    this.longestStreak = 0,
    this.hintsUsed = 0,
    Map<Difficulty, int>? winsByDifficulty,
  }) : winsByDifficulty = winsByDifficulty ??
            {for (final d in Difficulty.values) d: 0};

  int gamesPlayed;
  int gamesWon;
  int bestScore;
  int bestTimeSeconds;
  int fewestMoves;
  int totalMoves;
  int totalTimeSeconds;
  int currentStreak;
  int longestStreak;
  int hintsUsed;
  Map<Difficulty, int> winsByDifficulty;

  double get winRate => gamesPlayed == 0 ? 0 : gamesWon / gamesPlayed;
  double get averageMoves => gamesWon == 0 ? 0 : totalMoves / gamesWon;
  double get averageTimeSeconds =>
      gamesWon == 0 ? 0 : totalTimeSeconds / gamesWon;

  /// Mutates this object to fold in a completed game.
  void recordWin({
    required Difficulty difficulty,
    required int moves,
    required Duration elapsed,
    required int hints,
    required int score,
  }) {
    gamesPlayed++;
    gamesWon++;
    totalMoves += moves;
    totalTimeSeconds += elapsed.inSeconds;
    hintsUsed += hints;
    currentStreak++;
    if (currentStreak > longestStreak) longestStreak = currentStreak;
    if (score > bestScore) bestScore = score;
    if (bestTimeSeconds == 0 || elapsed.inSeconds < bestTimeSeconds) {
      bestTimeSeconds = elapsed.inSeconds;
    }
    if (fewestMoves == 0 || moves < fewestMoves) fewestMoves = moves;
    winsByDifficulty[difficulty] = (winsByDifficulty[difficulty] ?? 0) + 1;
  }

  void recordLoss() {
    gamesPlayed++;
    currentStreak = 0;
  }

  Map<String, dynamic> toJson() => {
        'gamesPlayed': gamesPlayed,
        'gamesWon': gamesWon,
        'bestScore': bestScore,
        'bestTimeSeconds': bestTimeSeconds,
        'fewestMoves': fewestMoves,
        'totalMoves': totalMoves,
        'totalTimeSeconds': totalTimeSeconds,
        'currentStreak': currentStreak,
        'longestStreak': longestStreak,
        'hintsUsed': hintsUsed,
        'winsByDifficulty': {
          for (final e in winsByDifficulty.entries) e.key.name: e.value,
        },
      };

  factory GameStats.fromJson(Map<String, dynamic> json) {
    final winsRaw = (json['winsByDifficulty'] as Map?) ?? {};
    final wins = <Difficulty, int>{};
    for (final d in Difficulty.values) {
      wins[d] = (winsRaw[d.name] as num?)?.toInt() ?? 0;
    }
    return GameStats(
      gamesPlayed: (json['gamesPlayed'] as num?)?.toInt() ?? 0,
      gamesWon: (json['gamesWon'] as num?)?.toInt() ?? 0,
      bestScore: (json['bestScore'] as num?)?.toInt() ?? 0,
      bestTimeSeconds: (json['bestTimeSeconds'] as num?)?.toInt() ?? 0,
      fewestMoves: (json['fewestMoves'] as num?)?.toInt() ?? 0,
      totalMoves: (json['totalMoves'] as num?)?.toInt() ?? 0,
      totalTimeSeconds: (json['totalTimeSeconds'] as num?)?.toInt() ?? 0,
      currentStreak: (json['currentStreak'] as num?)?.toInt() ?? 0,
      longestStreak: (json['longestStreak'] as num?)?.toInt() ?? 0,
      hintsUsed: (json['hintsUsed'] as num?)?.toInt() ?? 0,
      winsByDifficulty: wins,
    );
  }

  String encode() => jsonEncode(toJson());

  factory GameStats.decode(String src) =>
      GameStats.fromJson(jsonDecode(src) as Map<String, dynamic>);
}

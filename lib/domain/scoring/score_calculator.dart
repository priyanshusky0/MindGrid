import '../../data/models/difficulty.dart';

/// Player rank tiers awarded based on score for a single completed game.
enum Rank {
  bronze('Bronze', 0xFFCD7F32),
  silver('Silver', 0xFFC0C0C0),
  gold('Gold', 0xFFFFD700),
  master('Master', 0xFFB388FF);

  const Rank(this.label, this.colorValue);
  final String label;
  final int colorValue;
}

class ScoreBreakdown {
  ScoreBreakdown({
    required this.base,
    required this.timeBonus,
    required this.movePenalty,
    required this.hintPenalty,
    required this.multiplier,
    required this.total,
    required this.rank,
  });

  final int base;
  final int timeBonus;
  final int movePenalty;
  final int hintPenalty;
  final double multiplier;
  final int total;
  final Rank rank;
}

/// Computes the final score for a completed game.
///
/// Formula (all integers clamped to ≥ 0):
///   score = (base + timeBonus − movePenalty − hintPenalty) × difficulty.multiplier
///
///   base        = 1000
///   timeBonus   = max(0, 600 − seconds)  // every second saved adds 1
///   movePenalty = max(0, moves − optimalish) × 4
///                 where optimalish ≈ difficulty.shuffleMoves * 0.85
///   hintPenalty = hintsUsed × 75
///
/// Ranks:
///   master ≥ 4500, gold ≥ 3000, silver ≥ 1500, otherwise bronze.
///
/// The constants here aren't sacred — they're tuned so that a clean Easy run
/// lands in Silver/Gold, and a hint-heavy Expert run still rewards the
/// difficulty multiplier enough to compete.
ScoreBreakdown computeScore({
  required Difficulty difficulty,
  required int moves,
  required Duration elapsed,
  required int hintsUsed,
}) {
  const base = 1000;
  final timeBonus = (600 - elapsed.inSeconds).clamp(0, 600);
  final optimalish = (difficulty.shuffleMoves * 0.85).round();
  final movePenalty = ((moves - optimalish).clamp(0, 1 << 30)) * 4;
  final hintPenalty = hintsUsed * 75;

  final raw = (base + timeBonus - movePenalty - hintPenalty).clamp(0, 1 << 30);
  final total = (raw * difficulty.scoreMultiplier).round();

  final rank = switch (total) {
    >= 4500 => Rank.master,
    >= 3000 => Rank.gold,
    >= 1500 => Rank.silver,
    _ => Rank.bronze,
  };

  return ScoreBreakdown(
    base: base,
    timeBonus: timeBonus,
    movePenalty: movePenalty,
    hintPenalty: hintPenalty,
    multiplier: difficulty.scoreMultiplier,
    total: total,
    rank: rank,
  );
}

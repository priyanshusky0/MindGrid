import '../engine/puzzle_state.dart';

/// Manhattan distance: sum over all non-blank tiles of |Δrow| + |Δcol|
/// between the tile's current position and its goal position.
///
/// This is an admissible heuristic for the sliding puzzle — it never
/// overestimates the true cost — which means A* / IDA* using it are
/// guaranteed to return an optimal solution.
int manhattanDistance(PuzzleState s) {
  final n = s.size;
  var total = 0;
  for (var i = 0; i < s.tiles.length; i++) {
    final v = s.tiles[i];
    if (v == 0) continue;
    final goalIndex = v - 1; // tile k's goal slot is index k-1
    final dRow = (i ~/ n - goalIndex ~/ n).abs();
    final dCol = (i % n - goalIndex % n).abs();
    total += dRow + dCol;
  }
  return total;
}

/// Linear-conflict augmentation. Two tiles are in linear conflict when they
/// share their goal row/column, are both already in that row/column, but
/// are inverted relative to each other. Each such conflict forces at least
/// two *extra* moves beyond Manhattan, so adding 2 per conflict keeps the
/// heuristic admissible and significantly tightens the lower bound — often
/// reducing A*/IDA* node expansions by an order of magnitude on harder
/// 15-puzzle scrambles.
int linearConflict(PuzzleState s) {
  final n = s.size;
  var conflict = 0;

  // Row conflicts.
  for (var r = 0; r < n; r++) {
    for (var c1 = 0; c1 < n; c1++) {
      final v1 = s.tiles[r * n + c1];
      if (v1 == 0) continue;
      final goalRow1 = (v1 - 1) ~/ n;
      if (goalRow1 != r) continue;
      for (var c2 = c1 + 1; c2 < n; c2++) {
        final v2 = s.tiles[r * n + c2];
        if (v2 == 0) continue;
        final goalRow2 = (v2 - 1) ~/ n;
        if (goalRow2 != r) continue;
        if (v1 > v2) conflict += 2;
      }
    }
  }

  // Column conflicts (symmetric to the above).
  for (var c = 0; c < n; c++) {
    for (var r1 = 0; r1 < n; r1++) {
      final v1 = s.tiles[r1 * n + c];
      if (v1 == 0) continue;
      final goalCol1 = (v1 - 1) % n;
      if (goalCol1 != c) continue;
      for (var r2 = r1 + 1; r2 < n; r2++) {
        final v2 = s.tiles[r2 * n + c];
        if (v2 == 0) continue;
        final goalCol2 = (v2 - 1) % n;
        if (goalCol2 != c) continue;
        if (v1 > v2) conflict += 2;
      }
    }
  }

  return conflict;
}

/// Combined Manhattan + Linear Conflict — the default heuristic used by
/// the solver. Still admissible, dramatically faster than pure Manhattan
/// for deeper searches.
int manhattanWithConflict(PuzzleState s) =>
    manhattanDistance(s) + linearConflict(s);

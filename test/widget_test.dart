import 'package:flutter_test/flutter_test.dart';

import 'package:mind_iq/domain/ai/heuristics.dart';
import 'package:mind_iq/domain/ai/solver.dart';
import 'package:mind_iq/domain/engine/puzzle_state.dart';

void main() {
  group('PuzzleState', () {
    test('solved state has Manhattan distance of 0', () {
      final s = PuzzleState.solved(4);
      expect(manhattanDistance(s), 0);
      expect(manhattanWithConflict(s), 0);
      expect(s.isSolved, isTrue);
    });

    test('shuffled state is reachable by construction', () {
      final shuffled = shuffleFromSolved(4, 40, seed: 1);
      expect(shuffled.isSolved, isFalse);
      expect(isSolvable(shuffled), isTrue);
    });

    test('move() swaps tile into blank slot', () {
      final s = PuzzleState.solved(3);
      // Blank is at index 8. Slide tile from index 7 (value 8) into it.
      final next = s.move(7);
      expect(next.tiles[8], 8);
      expect(next.tiles[7], 0);
    });
  });

  group('A* solver', () {
    test('returns optimal short solution for easy scramble', () {
      final start = shuffleFromSolved(3, 6, seed: 1);
      final result = solveAStar(start);
      expect(result.success, isTrue);
      expect(result.path.last.isSolved, isTrue);
      // 3×3 with 6 random walks should solve in ≤ 6 moves.
      expect(result.moves, lessThanOrEqualTo(6));
    });

    test('hint suggests an adjacent tile', () {
      final start = shuffleFromSolved(3, 8, seed: 2);
      final tile = bestHintTileIndex(start);
      expect(tile, isNotNull);
      expect(start.neighbours(), contains(tile));
    });
  });
}

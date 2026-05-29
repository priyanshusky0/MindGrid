import '../engine/puzzle_state.dart';
import 'heuristics.dart';
import 'priority_queue.dart';

/// Result of a single solver invocation.
///
/// [path] is the sequence of board states from the starting position
/// through to the solved state, inclusive on both ends. Empty when the
/// search failed (e.g. expansion cap hit).
class SolveResult {
  SolveResult({
    required this.path,
    required this.exploredStates,
    required this.frontierPeak,
    required this.elapsed,
    required this.algorithm,
    required this.success,
  });

  final List<PuzzleState> path;
  final int exploredStates;
  final int frontierPeak;
  final Duration elapsed;
  final String algorithm;
  final bool success;

  int get moves => path.isEmpty ? 0 : path.length - 1;
}

class _AStarNode {
  _AStarNode(this.state, this.g, this.h, this.parent);
  final PuzzleState state;
  final int g; // moves from start
  final int h; // heuristic remaining
  final _AStarNode? parent;
  int get f => g + h;
}

/// Best-first A* search using Manhattan + linear-conflict.
///
/// Optimal when the heuristic is admissible (it is). For very hard 4×4
/// positions this can blow up RAM, so [maxExpansions] caps total work.
SolveResult solveAStar(
  PuzzleState start, {
  int maxExpansions = 200000,
}) {
  final sw = Stopwatch()..start();

  if (start.isSolved) {
    return SolveResult(
      path: [start],
      exploredStates: 0,
      frontierPeak: 0,
      elapsed: sw.elapsed,
      algorithm: 'A* (Manhattan + Linear Conflict)',
      success: true,
    );
  }

  final open = PriorityQueue<_AStarNode>((n) => n.f);
  final bestG = <PuzzleState, int>{};
  open.add(_AStarNode(start, 0, manhattanWithConflict(start), null));
  bestG[start] = 0;

  var expanded = 0;
  var peak = 1;

  while (open.isNotEmpty) {
    final node = open.removeFirst();
    if (node.state.isSolved) {
      // Reconstruct path by walking parent pointers.
      final path = <PuzzleState>[];
      _AStarNode? cur = node;
      while (cur != null) {
        path.add(cur.state);
        cur = cur.parent;
      }
      return SolveResult(
        path: path.reversed.toList(),
        exploredStates: expanded,
        frontierPeak: peak,
        elapsed: sw.elapsed,
        algorithm: 'A* (Manhattan + Linear Conflict)',
        success: true,
      );
    }
    expanded++;
    if (expanded > maxExpansions) break;

    final parentState = node.parent?.state;
    for (final n in node.state.neighbours()) {
      final next = node.state.move(n);
      if (next == parentState) continue; // skip immediate undo
      final tentativeG = node.g + 1;
      final prev = bestG[next];
      if (prev != null && prev <= tentativeG) continue;
      bestG[next] = tentativeG;
      open.add(_AStarNode(next, tentativeG, manhattanWithConflict(next), node));
      if (open.length > peak) peak = open.length;
    }
  }

  return SolveResult(
    path: const [],
    exploredStates: expanded,
    frontierPeak: peak,
    elapsed: sw.elapsed,
    algorithm: 'A* (Manhattan + Linear Conflict)',
    success: false,
  );
}

/// Tiny mutable counter — Dart has no pass-by-ref, so this is the cleanest
/// way to thread an integer through recursion without rebuilding a class.
class _Counter {
  int value = 0;
}

const int _infinity = 1 << 30;

class _IDAResult {
  _IDAResult(this.found, this.nextBound);
  final bool found;
  final int nextBound;
}

/// Iterative-Deepening A*.
///
/// Uses depth-first search with an `f = g + h` cutoff that grows each
/// iteration. Memory cost is O(solution depth), so this handles harder
/// scrambles that would defeat plain A*.
SolveResult solveIDAStar(
  PuzzleState start, {
  int maxExpansions = 2000000,
}) {
  final sw = Stopwatch()..start();

  if (start.isSolved) {
    return SolveResult(
      path: [start],
      exploredStates: 0,
      frontierPeak: 0,
      elapsed: sw.elapsed,
      algorithm: 'IDA* (Manhattan + Linear Conflict)',
      success: true,
    );
  }

  var bound = manhattanWithConflict(start);
  final path = <PuzzleState>[start];
  final expansions = _Counter();
  final peakDepth = _Counter()..value = 1;

  while (true) {
    final result = _ida(path, 0, bound, null, expansions, peakDepth, maxExpansions);
    if (result.found) {
      return SolveResult(
        path: List<PuzzleState>.from(path),
        exploredStates: expansions.value,
        frontierPeak: peakDepth.value,
        elapsed: sw.elapsed,
        algorithm: 'IDA* (Manhattan + Linear Conflict)',
        success: true,
      );
    }
    if (result.nextBound == _infinity || expansions.value >= maxExpansions) {
      return SolveResult(
        path: const [],
        exploredStates: expansions.value,
        frontierPeak: peakDepth.value,
        elapsed: sw.elapsed,
        algorithm: 'IDA* (Manhattan + Linear Conflict)',
        success: false,
      );
    }
    bound = result.nextBound;
  }
}

_IDAResult _ida(
  List<PuzzleState> path,
  int g,
  int bound,
  PuzzleState? previous,
  _Counter expansions,
  _Counter peakDepth,
  int maxExpansions,
) {
  final node = path.last;
  final f = g + manhattanWithConflict(node);
  if (f > bound) return _IDAResult(false, f);
  if (node.isSolved) return _IDAResult(true, f);
  if (expansions.value >= maxExpansions) return _IDAResult(false, _infinity);

  expansions.value++;
  if (path.length > peakDepth.value) peakDepth.value = path.length;

  var min = _infinity;
  for (final n in node.neighbours()) {
    final candidate = node.move(n);
    if (previous != null && candidate == previous) continue;
    path.add(candidate);
    final r = _ida(path, g + 1, bound, node, expansions, peakDepth, maxExpansions);
    if (r.found) return r;
    if (r.nextBound < min) min = r.nextBound;
    path.removeLast();
  }
  return _IDAResult(false, min);
}

/// Computes the best next move from [state].
///
/// Strategy:
///   1. Try A* with a tight expansion cap — instant for most positions.
///   2. Fall back to a 1-ply greedy pick (lowest heuristic neighbour) if
///      A* bails — this still produces a reasonable hint and never blocks
///      the UI thread.
///
/// Returns the *flat index of the tile* the player should slide next, or
/// `null` if the board is already solved.
int? bestHintTileIndex(PuzzleState state) {
  if (state.isSolved) return null;

  final result = solveAStar(state, maxExpansions: 60000);
  if (result.success && result.path.length >= 2) {
    final next = result.path[1];
    // The tile that moved is the one now sitting where the blank used to be.
    return state.tiles.indexOf(next.tiles[state.blankIndex]);
  }

  int? bestTile;
  var bestH = _infinity;
  for (final n in state.neighbours()) {
    final candidate = state.move(n);
    final h = manhattanWithConflict(candidate);
    if (h < bestH) {
      bestH = h;
      bestTile = n;
    }
  }
  return bestTile;
}

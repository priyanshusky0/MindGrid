import 'dart:async';

import 'package:flutter/foundation.dart';

import '../data/models/difficulty.dart';
import '../domain/ai/heuristics.dart';
import '../domain/ai/solver.dart';
import '../domain/engine/puzzle_state.dart';
import '../domain/scoring/score_calculator.dart';

enum GameStatus { idle, playing, paused, solved, watching }

/// Result of a finished game, surfaced to the UI for the win screen.
class GameOutcome {
  GameOutcome({
    required this.breakdown,
    required this.moves,
    required this.hintsUsed,
    required this.elapsed,
    required this.difficulty,
  });
  final ScoreBreakdown breakdown;
  final int moves;
  final int hintsUsed;
  final Duration elapsed;
  final Difficulty difficulty;
}

/// The single source of truth for an active puzzle session.
///
/// Holds the live [PuzzleState], elapsed time, move/hint counters, and a
/// pointer at the currently highlighted hint tile. Also drives the
/// "Watch AI Solve" replay, which steps through the solver's path.
class GameProvider extends ChangeNotifier {
  GameProvider();

  PuzzleState _state = PuzzleState.solved(4);
  Difficulty _difficulty = Difficulty.easy;
  BoardSize _boardSize = BoardSize.four;

  int _moves = 0;
  int _hintsUsed = 0;
  int? _hintTileIndex;
  GameStatus _status = GameStatus.idle;
  GameOutcome? _outcome;

  final Stopwatch _stopwatch = Stopwatch();
  Timer? _ticker;
  Duration _elapsed = Duration.zero;

  // AI visualisation playback state.
  List<PuzzleState> _solvePath = const [];
  int _solveCursor = 0;
  Timer? _replayTimer;
  SolveResult? _lastSolve;

  // ── Getters ────────────────────────────────────────────────────────────

  PuzzleState get state => _state;
  Difficulty get difficulty => _difficulty;
  BoardSize get boardSize => _boardSize;
  int get moves => _moves;
  int get hintsUsed => _hintsUsed;
  int? get hintTileIndex => _hintTileIndex;
  GameStatus get status => _status;
  Duration get elapsed => _elapsed;
  GameOutcome? get outcome => _outcome;
  SolveResult? get lastSolve => _lastSolve;
  int get manhattan => manhattanDistance(_state);
  int get heuristic => manhattanWithConflict(_state);

  int get hintsRemaining =>
      (_difficulty.hintsAllowed - _hintsUsed).clamp(0, 1 << 30);

  bool get isSolved => _state.isSolved;
  bool get canUndo => false; // hook for future replay/undo system

  // ── Lifecycle ──────────────────────────────────────────────────────────

  void startNewGame({
    required Difficulty difficulty,
    BoardSize boardSize = BoardSize.four,
    int? seed,
  }) {
    _difficulty = difficulty;
    _boardSize = boardSize;
    _state = shuffleFromSolved(boardSize.dimension, difficulty.shuffleMoves, seed: seed);
    _moves = 0;
    _hintsUsed = 0;
    _hintTileIndex = null;
    _outcome = null;
    _solvePath = const [];
    _solveCursor = 0;
    _stopwatch
      ..reset()
      ..start();
    _elapsed = Duration.zero;
    _startTicker();
    _status = GameStatus.playing;
    notifyListeners();
  }

  void pause() {
    if (_status != GameStatus.playing) return;
    _stopwatch.stop();
    _ticker?.cancel();
    _status = GameStatus.paused;
    notifyListeners();
  }

  void resume() {
    if (_status != GameStatus.paused) return;
    _stopwatch.start();
    _startTicker();
    _status = GameStatus.playing;
    notifyListeners();
  }

  void abandon() {
    _stopwatch.stop();
    _ticker?.cancel();
    _replayTimer?.cancel();
    _status = GameStatus.idle;
    notifyListeners();
  }

  // ── Player moves ───────────────────────────────────────────────────────

  /// Attempts to slide the tile at [tileIndex] into the blank.
  /// Returns true on success. No-op if the tile isn't adjacent to the blank.
  bool tryMove(int tileIndex) {
    if (_status != GameStatus.playing) return false;
    if (!_state.neighbours().contains(tileIndex)) return false;
    _state = _state.move(tileIndex);
    _moves++;
    _hintTileIndex = null; // any move invalidates the hint
    if (_state.isSolved) {
      _finalise();
    }
    notifyListeners();
    return true;
  }

  /// Computes a hint and stores the recommended tile index for the UI to
  /// highlight. Uses A* with a tight cap, falling back to greedy descent.
  Future<void> requestHint() async {
    if (_status != GameStatus.playing) return;
    _hintsUsed++;
    // Run on a microtask boundary so the spinner has a chance to render
    // even for the rare slow case where A* hits the cap.
    await Future<void>.delayed(Duration.zero);
    _hintTileIndex = bestHintTileIndex(_state);
    notifyListeners();
  }

  void clearHint() {
    _hintTileIndex = null;
    notifyListeners();
  }

  // ── AI solve visualisation ─────────────────────────────────────────────

  /// Runs the solver from the current position and prepares replay.
  ///
  /// Tries A* first (fast on most positions); if it bails, falls back to
  /// IDA* which uses bounded memory at the cost of more compute.
  Future<SolveResult> runSolverFromCurrent() async {
    _replayTimer?.cancel();
    _stopwatch.stop();
    _ticker?.cancel();
    _status = GameStatus.watching;
    notifyListeners();

    // Yield to the frame so the loading UI paints before the solver blocks.
    await Future<void>.delayed(const Duration(milliseconds: 16));

    var result = solveAStar(_state, maxExpansions: 250000);
    if (!result.success) {
      result = solveIDAStar(_state, maxExpansions: 2500000);
    }
    _lastSolve = result;
    _solvePath = result.path;
    _solveCursor = 0;
    notifyListeners();
    return result;
  }

  /// Steps through the saved solve path at a fixed cadence.
  void startReplay({Duration step = const Duration(milliseconds: 320)}) {
    if (_solvePath.isEmpty) return;
    _replayTimer?.cancel();
    _replayTimer = Timer.periodic(step, (timer) {
      _solveCursor++;
      if (_solveCursor >= _solvePath.length) {
        timer.cancel();
        _state = _solvePath.last;
        notifyListeners();
        return;
      }
      _state = _solvePath[_solveCursor];
      notifyListeners();
    });
  }

  void stopReplay() {
    _replayTimer?.cancel();
  }

  // ── Internals ──────────────────────────────────────────────────────────

  void _startTicker() {
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(milliseconds: 200), (_) {
      _elapsed = _stopwatch.elapsed;
      notifyListeners();
    });
  }

  void _finalise() {
    _stopwatch.stop();
    _ticker?.cancel();
    _elapsed = _stopwatch.elapsed;
    final breakdown = computeScore(
      difficulty: _difficulty,
      moves: _moves,
      elapsed: _elapsed,
      hintsUsed: _hintsUsed,
    );
    _outcome = GameOutcome(
      breakdown: breakdown,
      moves: _moves,
      hintsUsed: _hintsUsed,
      elapsed: _elapsed,
      difficulty: _difficulty,
    );
    _status = GameStatus.solved;
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _replayTimer?.cancel();
    super.dispose();
  }
}

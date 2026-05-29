import 'package:flutter/material.dart';

/// Defines the difficulty levels for the puzzle.
///
/// Each level controls:
///  - [shuffleMoves]: number of random valid moves applied from the goal state
///    when generating a new puzzle. Generating from the goal guarantees
///    solvability without needing to run a parity check.
///  - [timeLimitSeconds]: soft time pressure used for scoring (null = none).
///  - [scoreMultiplier]: multiplier applied to the base score.
///  - [hintsAllowed]: how many AI hints the player may use before incurring
///    a heavy score penalty (still allowed, just penalised).
enum Difficulty {
  easy(
    label: 'Easy',
    shuffleMoves: 30,
    timeLimitSeconds: null,
    scoreMultiplier: 1.0,
    hintsAllowed: 6,
    color: Color(0xFF34D399),
  ),
  medium(
    label: 'Medium',
    shuffleMoves: 60,
    timeLimitSeconds: 480,
    scoreMultiplier: 1.5,
    hintsAllowed: 4,
    color: Color(0xFF60A5FA),
  ),
  hard(
    label: 'Hard',
    shuffleMoves: 120,
    timeLimitSeconds: 360,
    scoreMultiplier: 2.25,
    hintsAllowed: 2,
    color: Color(0xFFF59E0B),
  ),
  expert(
    label: 'Expert',
    shuffleMoves: 200,
    timeLimitSeconds: 240,
    scoreMultiplier: 3.5,
    hintsAllowed: 1,
    color: Color(0xFFEF4444),
  );

  const Difficulty({
    required this.label,
    required this.shuffleMoves,
    required this.timeLimitSeconds,
    required this.scoreMultiplier,
    required this.hintsAllowed,
    required this.color,
  });

  final String label;
  final int shuffleMoves;
  final int? timeLimitSeconds;
  final double scoreMultiplier;
  final int hintsAllowed;
  final Color color;
}

enum BoardSize {
  three(3, '3 × 3'),
  four(4, '4 × 4'),
  five(5, '5 × 5');

  const BoardSize(this.dimension, this.label);
  final int dimension;
  final String label;

  int get tiles => dimension * dimension;
}

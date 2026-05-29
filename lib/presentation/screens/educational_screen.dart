import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../domain/ai/heuristics.dart';
import '../../domain/engine/puzzle_state.dart';
import '../widgets/glass_card.dart';
import '../widgets/gradient_background.dart';
import '../widgets/section_header.dart';

/// Interactive primer on the algorithms that power MindGrid.
///
/// Designed for a research-internship reviewer: every concept (heuristics,
/// admissibility, A*, IDA*, solvability) gets a short prose explanation
/// paired with a live computation on a small example board.
class EducationalScreen extends StatefulWidget {
  const EducationalScreen({super.key});

  @override
  State<EducationalScreen> createState() => _EducationalScreenState();
}

class _EducationalScreenState extends State<EducationalScreen> {
  late PuzzleState _example;

  @override
  void initState() {
    super.initState();
    // Pick a small, hand-tunable 3×3 example so the explainer numbers fit
    // on one screen. We start with the solved state shifted by a couple of
    // moves — close enough that the heuristic numbers stay legible.
    _example = shuffleFromSolved(3, 6, seed: 42);
  }

  void _shuffleExample() {
    setState(() {
      _example = shuffleFromSolved(3, 6, seed: DateTime.now().millisecond);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('How AI Solves')),
      body: GradientBackground(
        intensity: 0.4,
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            children: [
              const SectionHeader(
                title: 'Heuristics',
                subtitle:
                    'A heuristic estimates how far a state is from the goal. A good one is *admissible* — it never overestimates.',
              ),
              const SizedBox(height: 14),
              GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Manhattan distance',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'For each tile, count how many rows + columns it is from where it belongs. Add those up.',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                    ),
                    const SizedBox(height: 14),
                    _MiniBoard(state: _example),
                    const SizedBox(height: 14),
                    _Equation(parts: [
                      ('Manhattan', '${manhattanDistance(_example)}'),
                      ('Linear conflict', '${linearConflict(_example)}'),
                      ('h(s)', '${manhattanWithConflict(_example)}'),
                    ]),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        OutlinedButton.icon(
                          onPressed: _shuffleExample,
                          icon: const Icon(Icons.shuffle_rounded, size: 18),
                          label: const Text('Reshuffle example'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              const SectionHeader(
                title: 'A* search',
                subtitle:
                    'A* picks the node with the lowest f = g + h next: g moves taken so far, h heuristic remaining.',
              ),
              const SizedBox(height: 14),
              GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _Step(
                      number: 1,
                      title: 'Open frontier',
                      body:
                          'Start with the initial state on a priority queue keyed by f-value.',
                    ),
                    _Step(
                      number: 2,
                      title: 'Pop the best node',
                      body:
                          'Remove the lowest-f node. If it is the goal, reconstruct the path through parent pointers.',
                    ),
                    _Step(
                      number: 3,
                      title: 'Expand neighbours',
                      body:
                          'Generate states by sliding each tile next to the blank. Skip the immediate undo move.',
                    ),
                    _Step(
                      number: 4,
                      title: 'Update best-known g',
                      body:
                          'Push each neighbour with its new f. If we have already seen it via a shorter path, drop it.',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              const SectionHeader(
                title: 'When A* runs out of memory',
                subtitle:
                    'Hard 4×4 positions can balloon the frontier. MindGrid falls back to IDA*.',
              ),
              const SizedBox(height: 14),
              GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'IDA* — Iterative Deepening A*',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'IDA* runs depth-first search with an upper bound on f. If no solution is found, the bound is raised to the minimum f that exceeded it last iteration, and we search again. Memory cost stays linear in solution depth.',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                            height: 1.5,
                          ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              const SectionHeader(
                title: 'Solvability',
                subtitle:
                    'Half of all random 15-puzzles are *unsolvable*. Here is how to tell.',
              ),
              const SizedBox(height: 14),
              GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Inversion-count rule',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Count pairs (i, j) where i appears before j in row-major order but i > j. Then:',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                            height: 1.5,
                          ),
                    ),
                    const SizedBox(height: 12),
                    _Bullet('Odd N: solvable ⇔ inversions are even.'),
                    _Bullet('Even N: solvable ⇔ (inversions + blank row from bottom) is odd.'),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Theme.of(context)
                            .colorScheme
                            .primary
                            .withValues(alpha: 0.10),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        'MindGrid sidesteps the check entirely by generating shuffles via random walks from the solved state — every position you see is reachable by construction.',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              height: 1.5,
                            ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MiniBoard extends StatelessWidget {
  const _MiniBoard({required this.state});
  final PuzzleState state;

  @override
  Widget build(BuildContext context) {
    final n = state.size;
    return AspectRatio(
      aspectRatio: 1,
      child: LayoutBuilder(builder: (context, c) {
        final side = c.biggest.shortestSide;
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: state.tiles.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: n,
            mainAxisSpacing: 6,
            crossAxisSpacing: 6,
          ),
          itemBuilder: (_, i) {
            final v = state.tiles[i];
            if (v == 0) {
              return Container(
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(10),
                ),
              );
            }
            final goalIdx = v - 1;
            final dRow = (i ~/ n - goalIdx ~/ n).abs();
            final dCol = (i % n - goalIdx % n).abs();
            final dist = dRow + dCol;
            return Container(
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.ember, AppColors.rose],
                ),
                borderRadius: BorderRadius.circular(10),
              ),
              alignment: Alignment.center,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '$v',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                      fontSize: side / n * 0.22,
                    ),
                  ),
                  Text(
                    'd=$dist',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.85),
                      fontSize: side / n * 0.10,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            );
          },
        );
      }),
    );
  }
}

class _Equation extends StatelessWidget {
  const _Equation({required this.parts});
  final List<(String, String)> parts;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        for (final (label, value) in parts)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: scheme.primary.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: scheme.primary.withValues(alpha: 0.25)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(width: 6),
                Text(
                  value,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w900,
                        color: scheme.primary,
                      ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({required this.number, required this.title, required this.body});
  final int number;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 28,
            height: 28,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: scheme.primary.withValues(alpha: 0.15),
            ),
            child: Text(
              '$number',
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w900,
                    color: scheme.primary,
                  ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  body,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                        height: 1.45,
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Bullet extends StatelessWidget {
  const _Bullet(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('• '),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    height: 1.45,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

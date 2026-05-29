import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/utils/format.dart';
import '../../domain/scoring/score_calculator.dart';
import '../../providers/game_provider.dart';
import '../../providers/settings_provider.dart';
import '../../providers/stats_provider.dart';
import '../widgets/glass_card.dart';
import '../widgets/gradient_background.dart';
import '../widgets/puzzle_board.dart';
import '../widgets/stat_pill.dart';
import 'ai_solve_screen.dart';

class GameScreen extends StatelessWidget {
  const GameScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('MindGrid'),
        actions: [
          Consumer<GameProvider>(
            builder: (_, g, __) {
              if (g.status == GameStatus.playing) {
                return IconButton(
                  icon: const Icon(Icons.pause_rounded),
                  onPressed: g.pause,
                );
              }
              if (g.status == GameStatus.paused) {
                return IconButton(
                  icon: const Icon(Icons.play_arrow_rounded),
                  onPressed: g.resume,
                );
              }
              return const SizedBox.shrink();
            },
          ),
          IconButton(
            tooltip: 'Restart',
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () {
              final g = context.read<GameProvider>();
              g.startNewGame(difficulty: g.difficulty, boardSize: g.boardSize);
            },
          ),
        ],
      ),
      body: GradientBackground(
        intensity: 0.5,
        child: SafeArea(
          child: Consumer<GameProvider>(
            builder: (_, game, __) {
              return Column(
                children: [
                  const SizedBox(height: 8),
                  _Hud(game: game),
                  const SizedBox(height: 20),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Center(
                        child: PuzzleBoard(
                          state: game.state,
                          hintTileIndex: game.hintTileIndex,
                          disabled: game.status != GameStatus.playing,
                          onTileTap: (i) => _handleTap(context, i),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  _Controls(game: game),
                  const SizedBox(height: 18),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  void _handleTap(BuildContext context, int tileIndex) {
    final game = context.read<GameProvider>();
    final settings = context.read<SettingsProvider>();
    final moved = game.tryMove(tileIndex);
    if (moved && settings.haptics) HapticFeedback.selectionClick();
    if (moved && game.isSolved) {
      _onSolved(context);
    }
  }

  void _onSolved(BuildContext context) async {
    final game = context.read<GameProvider>();
    final stats = context.read<StatsProvider>();
    final settings = context.read<SettingsProvider>();
    final outcome = game.outcome!;
    if (settings.haptics) HapticFeedback.heavyImpact();
    await stats.recordWin(
      difficulty: outcome.difficulty,
      moves: outcome.moves,
      elapsed: outcome.elapsed,
      hints: outcome.hintsUsed,
      score: outcome.breakdown.total,
    );
    if (!context.mounted) return;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _WinSheet(outcome: outcome),
    );
  }
}

class _Hud extends StatelessWidget {
  const _Hud({required this.game});
  final GameProvider game;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          Expanded(
            child: GlassCard(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Time',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    formatDuration(game.elapsed),
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w900,
                          letterSpacing: -0.5,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: GlassCard(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Moves',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${game.moves}',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w900,
                          letterSpacing: -0.5,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: GlassCard(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Heuristic',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${game.heuristic}',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w900,
                          letterSpacing: -0.5,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Controls extends StatelessWidget {
  const _Controls({required this.game});
  final GameProvider game;

  @override
  Widget build(BuildContext context) {
    final hintsLeft = game.hintsRemaining;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              StatPill(
                label: 'Difficulty',
                value: game.difficulty.label,
                icon: Icons.tune,
                accent: game.difficulty.color,
              ),
              const SizedBox(width: 8),
              StatPill(
                label: 'Hints',
                value: '$hintsLeft left',
                icon: Icons.tips_and_updates_outlined,
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: game.status == GameStatus.playing
                      ? () async {
                          await game.requestHint();
                          if (!context.mounted) return;
                          if (game.hintTileIndex == null) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('No hint available — try a different tile.'),
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                          }
                        }
                      : null,
                  icon: const Icon(Icons.tips_and_updates_outlined),
                  label: const Text('Hint'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton.icon(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const AiSolveScreen()),
                  ),
                  icon: const Icon(Icons.auto_awesome_outlined),
                  label: const Text('Watch AI'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _WinSheet extends StatelessWidget {
  const _WinSheet({required this.outcome});
  final GameOutcome outcome;

  @override
  Widget build(BuildContext context) {
    final b = outcome.breakdown;
    final scheme = Theme.of(context).colorScheme;
    return DraggableScrollableSheet(
      initialChildSize: 0.7,
      minChildSize: 0.5,
      maxChildSize: 0.92,
      builder: (_, controller) {
        return Container(
          decoration: BoxDecoration(
            color: scheme.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: ListView(
            controller: controller,
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
            children: [
              Center(
                child: Container(
                  width: 44,
                  height: 5,
                  decoration: BoxDecoration(
                    color: scheme.outlineVariant,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Center(
                child: Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [
                        Color(b.rank.colorValue),
                        Color.lerp(Color(b.rank.colorValue), Colors.black, 0.3)!,
                      ],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Color(b.rank.colorValue).withValues(alpha: 0.5),
                        blurRadius: 28,
                        offset: const Offset(0, 12),
                      ),
                    ],
                  ),
                  child: const Icon(Icons.emoji_events_rounded,
                      color: Colors.white, size: 56),
                ),
              ),
              const SizedBox(height: 18),
              Center(
                child: Text(
                  'Puzzle solved',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w900,
                      ),
                ),
              ),
              const SizedBox(height: 4),
              Center(
                child: Text(
                  '${b.rank.label} · ${outcome.difficulty.label}',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                ),
              ),
              const SizedBox(height: 24),
              Center(
                child: Text(
                  formatNumber(b.total),
                  style: Theme.of(context).textTheme.displayMedium?.copyWith(
                        fontWeight: FontWeight.w900,
                        color: Color(b.rank.colorValue),
                        letterSpacing: -2,
                      ),
                ),
              ),
              const SizedBox(height: 4),
              Center(
                child: Text(
                  'score',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                ),
              ),
              const SizedBox(height: 24),
              GlassCard(
                child: Column(
                  children: [
                    _row(context, 'Time', formatDuration(outcome.elapsed)),
                    _divider(context),
                    _row(context, 'Moves', '${outcome.moves}'),
                    _divider(context),
                    _row(context, 'Hints used', '${outcome.hintsUsed}'),
                    _divider(context),
                    _row(context, 'Time bonus', '+${b.timeBonus}'),
                    _divider(context),
                    _row(context, 'Move penalty', '-${b.movePenalty}'),
                    _divider(context),
                    _row(context, 'Hint penalty', '-${b.hintPenalty}'),
                    _divider(context),
                    _row(context, 'Difficulty', '×${b.multiplier}'),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close),
                      label: const Text('Close'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () {
                        final game = context.read<GameProvider>();
                        game.startNewGame(
                          difficulty: outcome.difficulty,
                          boardSize: game.boardSize,
                        );
                        Navigator.of(context).pop();
                      },
                      icon: const Icon(Icons.replay_rounded),
                      label: const Text('Play again'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _row(BuildContext context, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
          ),
          Text(
            value,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
          ),
        ],
      ),
    );
  }

  Widget _divider(BuildContext context) => Divider(
        height: 1,
        color: Theme.of(context).colorScheme.outlineVariant.withValues(alpha: 0.4),
      );
}

extension on Rank {
  // Kept for completeness; allows other widgets to colour-key by rank.
  // ignore: unused_element
  Color get color => Color(colorValue);
}

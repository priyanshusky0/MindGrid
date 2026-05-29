import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils/format.dart';
import '../../domain/ai/solver.dart';
import '../../providers/game_provider.dart';
import '../widgets/glass_card.dart';
import '../widgets/gradient_background.dart';
import '../widgets/puzzle_board.dart';

/// Live visualisation of the AI solving from the current position.
///
/// Runs the solver once on mount (off the build thread via a tiny delay)
/// and then animates the resulting state sequence. Surfaces algorithm
/// telemetry (states explored, frontier peak, elapsed) so the user can see
/// what the search actually did.
class AiSolveScreen extends StatefulWidget {
  const AiSolveScreen({super.key});

  @override
  State<AiSolveScreen> createState() => _AiSolveScreenState();
}

class _AiSolveScreenState extends State<AiSolveScreen> {
  bool _running = true;
  SolveResult? _result;
  double _speed = 1.0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _solve());
  }

  Future<void> _solve() async {
    final game = context.read<GameProvider>();
    final result = await game.runSolverFromCurrent();
    setState(() {
      _result = result;
      _running = false;
    });
    if (result.success) {
      game.startReplay(step: _stepDuration());
    }
  }

  Duration _stepDuration() =>
      Duration(milliseconds: (350 / _speed).round().clamp(80, 1200));

  @override
  void dispose() {
    context.read<GameProvider>().stopReplay();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final game = context.watch<GameProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Watch AI Solve')),
      body: GradientBackground(
        intensity: 0.5,
        child: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 8),
              _SolverHud(result: _result, running: _running),
              const SizedBox(height: 18),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Center(
                    child: PuzzleBoard(
                      state: game.state,
                      onTileTap: (_) {},
                      disabled: true,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              _Controls(
                speed: _speed,
                onSpeed: (v) {
                  setState(() => _speed = v);
                  // Restart replay with the new cadence if we're mid-flight.
                  game.stopReplay();
                  game.startReplay(step: _stepDuration());
                },
                onReplay: () {
                  // Reset the visible board to the start of the path.
                  if (_result == null || !_result!.success) return;
                  game.stopReplay();
                  game.startReplay(step: _stepDuration());
                },
              ),
              const SizedBox(height: 18),
            ],
          ),
        ),
      ),
    );
  }
}

class _SolverHud extends StatelessWidget {
  const _SolverHud({required this.result, required this.running});
  final SolveResult? result;
  final bool running;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: GlassCard(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.auto_awesome_outlined, color: scheme.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    running
                        ? 'Searching…'
                        : (result?.success ?? false)
                            ? result!.algorithm
                            : 'Search bailed out — try fewer scramble moves.',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (running)
              const LinearProgressIndicator()
            else if (result != null)
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  _Metric(label: 'Path cost', value: '${result!.moves}'),
                  _Metric(
                    label: 'Explored',
                    value: formatNumber(result!.exploredStates),
                  ),
                  _Metric(label: 'Frontier peak', value: '${result!.frontierPeak}'),
                  _Metric(
                    label: 'Elapsed',
                    value: '${result!.elapsed.inMilliseconds} ms',
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(10),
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
                  fontWeight: FontWeight.w800,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
          ),
        ],
      ),
    );
  }
}

class _Controls extends StatelessWidget {
  const _Controls({
    required this.speed,
    required this.onSpeed,
    required this.onReplay,
  });
  final double speed;
  final ValueChanged<double> onSpeed;
  final VoidCallback onReplay;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: GlassCard(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                const Icon(Icons.speed_rounded, size: 18),
                const SizedBox(width: 8),
                Text(
                  'Speed',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const Spacer(),
                Text('${speed.toStringAsFixed(1)}×',
                    style: Theme.of(context).textTheme.titleSmall),
              ],
            ),
            Slider(
              value: speed,
              min: 0.5,
              max: 4.0,
              divisions: 7,
              onChanged: onSpeed,
            ),
            const SizedBox(height: 4),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: onReplay,
                icon: const Icon(Icons.replay_rounded),
                label: const Text('Replay from start'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

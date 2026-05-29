import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/models/difficulty.dart';
import '../../providers/game_provider.dart';
import '../widgets/glass_card.dart';
import '../widgets/gradient_background.dart';
import 'game_screen.dart';

class DifficultyScreen extends StatefulWidget {
  const DifficultyScreen({super.key});

  @override
  State<DifficultyScreen> createState() => _DifficultyScreenState();
}

class _DifficultyScreenState extends State<DifficultyScreen> {
  Difficulty _difficulty = Difficulty.medium;
  BoardSize _size = BoardSize.four;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('New Game')),
      body: GradientBackground(
        intensity: 0.6,
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            children: [
              Text(
                'Difficulty',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: 12),
              for (final d in Difficulty.values)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _DifficultyTile(
                    difficulty: d,
                    selected: _difficulty == d,
                    onTap: () => setState(() => _difficulty = d),
                  ),
                ),
              const SizedBox(height: 16),
              Text(
                'Board size',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  for (final s in BoardSize.values) ...[
                    Expanded(
                      child: _BoardSizeChip(
                        size: s,
                        selected: _size == s,
                        onTap: () => setState(() => _size = s),
                      ),
                    ),
                    if (s != BoardSize.values.last) const SizedBox(width: 10),
                  ],
                ],
              ),
              const SizedBox(height: 28),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () {
                    context
                        .read<GameProvider>()
                        .startNewGame(difficulty: _difficulty, boardSize: _size);
                    Navigator.of(context).pushReplacement(
                      MaterialPageRoute(builder: (_) => const GameScreen()),
                    );
                  },
                  icon: const Icon(Icons.play_arrow_rounded),
                  label: const Text('Start'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DifficultyTile extends StatelessWidget {
  const _DifficultyTile({
    required this.difficulty,
    required this.selected,
    required this.onTap,
  });
  final Difficulty difficulty;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return GlassCard(
      onTap: onTap,
      borderColor: selected ? difficulty.color : null,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: difficulty.color.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(_iconFor(difficulty), color: difficulty.color),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  difficulty.label,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                ),
                Text(
                  '${difficulty.shuffleMoves} shuffle moves · ${difficulty.scoreMultiplier}× score',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                ),
              ],
            ),
          ),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: selected
                ? Icon(Icons.check_circle, color: difficulty.color, key: const ValueKey('on'))
                : Icon(Icons.radio_button_unchecked,
                    color: scheme.outline, key: const ValueKey('off')),
          ),
        ],
      ),
    );
  }

  IconData _iconFor(Difficulty d) => switch (d) {
        Difficulty.easy => Icons.eco_outlined,
        Difficulty.medium => Icons.terrain_outlined,
        Difficulty.hard => Icons.local_fire_department_outlined,
        Difficulty.expert => Icons.workspace_premium_outlined,
      };
}

class _BoardSizeChip extends StatelessWidget {
  const _BoardSizeChip({
    required this.size,
    required this.selected,
    required this.onTap,
  });
  final BoardSize size;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 18),
        decoration: BoxDecoration(
          color: selected
              ? scheme.primary.withValues(alpha: 0.16)
              : scheme.surface.withValues(alpha: 0.7),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected
                ? scheme.primary
                : scheme.outlineVariant.withValues(alpha: 0.6),
            width: selected ? 2 : 1,
          ),
        ),
        child: Column(
          children: [
            Text(
              size.label,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: selected ? scheme.primary : scheme.onSurface,
                  ),
            ),
            const SizedBox(height: 2),
            Text(
              '${size.tiles - 1} tiles',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

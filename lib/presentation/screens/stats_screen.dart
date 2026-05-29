import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/format.dart';
import '../../data/models/difficulty.dart';
import '../../providers/stats_provider.dart';
import '../widgets/glass_card.dart';
import '../widgets/gradient_background.dart';
import '../widgets/section_header.dart';

class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final stats = context.watch<StatsProvider>().stats;
    return Scaffold(
      appBar: AppBar(title: const Text('Statistics')),
      body: GradientBackground(
        intensity: 0.5,
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            children: [
              const SectionHeader(
                title: 'Overview',
                subtitle: 'Lifetime performance across every game.',
              ),
              const SizedBox(height: 14),
              GridView(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 1.4,
                ),
                children: [
                  _StatTile(
                    label: 'Best score',
                    value: formatNumber(stats.bestScore),
                    icon: Icons.workspace_premium_outlined,
                    accent: AppColors.gold,
                  ),
                  _StatTile(
                    label: 'Games won',
                    value: formatNumber(stats.gamesWon),
                    icon: Icons.emoji_events_outlined,
                    accent: AppColors.ember,
                  ),
                  _StatTile(
                    label: 'Win rate',
                    value: '${(stats.winRate * 100).toStringAsFixed(0)}%',
                    icon: Icons.percent_rounded,
                    accent: const Color(0xFF2DD4BF),
                  ),
                  _StatTile(
                    label: 'Longest streak',
                    value: '${stats.longestStreak}',
                    icon: Icons.local_fire_department_outlined,
                    accent: const Color(0xFFEF4444),
                  ),
                  _StatTile(
                    label: 'Best time',
                    value: stats.bestTimeSeconds == 0
                        ? '—'
                        : formatDuration(Duration(seconds: stats.bestTimeSeconds)),
                    icon: Icons.timer_outlined,
                    accent: AppColors.jade,
                  ),
                  _StatTile(
                    label: 'Fewest moves',
                    value: stats.fewestMoves == 0 ? '—' : '${stats.fewestMoves}',
                    icon: Icons.swap_horiz_rounded,
                    accent: AppColors.rose,
                  ),
                ],
              ),
              const SizedBox(height: 24),
              const SectionHeader(
                title: 'Wins by difficulty',
                subtitle: 'Where you are spending most of your brain power.',
              ),
              const SizedBox(height: 14),
              GlassCard(
                child: Column(
                  children: [
                    for (final d in Difficulty.values) ...[
                      _DiffRow(d: d, wins: stats.winsByDifficulty[d] ?? 0,
                          total: stats.gamesWon),
                      if (d != Difficulty.values.last)
                        Divider(
                          height: 16,
                          color: Theme.of(context)
                              .colorScheme
                              .outlineVariant
                              .withValues(alpha: 0.4),
                        ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 24),
              const SectionHeader(title: 'Averages'),
              const SizedBox(height: 14),
              GlassCard(
                child: Column(
                  children: [
                    _AvgRow(
                      label: 'Average moves per win',
                      value: stats.averageMoves.toStringAsFixed(1),
                    ),
                    const SizedBox(height: 12),
                    _AvgRow(
                      label: 'Average solving time',
                      value: stats.averageTimeSeconds == 0
                          ? '—'
                          : formatDuration(
                              Duration(seconds: stats.averageTimeSeconds.round())),
                    ),
                    const SizedBox(height: 12),
                    _AvgRow(
                      label: 'Total hints used',
                      value: formatNumber(stats.hintsUsed),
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

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.label,
    required this.value,
    required this.icon,
    required this.accent,
  });
  final String label;
  final String value;
  final IconData icon;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: accent, size: 20),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.8,
                    ),
              ),
              Text(
                label,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DiffRow extends StatelessWidget {
  const _DiffRow({required this.d, required this.wins, required this.total});
  final Difficulty d;
  final int wins;
  final int total;

  @override
  Widget build(BuildContext context) {
    final ratio = total == 0 ? 0.0 : (wins / total).clamp(0, 1).toDouble();
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: d.color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 12),
        SizedBox(
          width: 80,
          child: Text(
            d.label,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
        ),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: ratio,
              minHeight: 8,
              backgroundColor:
                  Theme.of(context).colorScheme.surfaceContainerHighest,
              color: d.color,
            ),
          ),
        ),
        const SizedBox(width: 12),
        SizedBox(
          width: 36,
          child: Text(
            '$wins',
            textAlign: TextAlign.end,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
          ),
        ),
      ],
    );
  }
}

class _AvgRow extends StatelessWidget {
  const _AvgRow({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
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
    );
  }
}

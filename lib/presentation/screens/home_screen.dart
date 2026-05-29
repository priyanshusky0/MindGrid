import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/format.dart';
import '../../data/models/difficulty.dart';
import '../../providers/game_provider.dart';
import '../../providers/stats_provider.dart';
import '../widgets/entrance.dart';
import '../widgets/glass_card.dart';
import '../widgets/gradient_background.dart';
import '../widgets/section_header.dart';
import 'achievements_screen.dart';
import 'difficulty_screen.dart';
import 'educational_screen.dart';
import 'game_screen.dart';
import 'settings_screen.dart';
import 'stats_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final stats = context.watch<StatsProvider>();
    final recommended = stats.recommendedDifficulty;

    return Scaffold(
      body: GradientBackground(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
            children: [
              FadeSlideIn(child: _Header()),
              const SizedBox(height: 24),
              FadeSlideIn(
                delay: const Duration(milliseconds: 80),
                child: _SkillCard(skill: stats.skillScore, recommended: recommended),
              ),
              const SizedBox(height: 20),
              FadeSlideIn(
                delay: const Duration(milliseconds: 160),
                child: _PrimaryCta(
                  onPlay: () => _startGame(context, recommended),
                  onCustom: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const DifficultyScreen()),
                  ),
                  recommended: recommended,
                ),
              ),
              const SizedBox(height: 24),
              FadeSlideIn(
                delay: const Duration(milliseconds: 240),
                child: const SectionHeader(
                  title: 'Explore',
                  subtitle: 'Dig into the algorithms or check your progress.',
                ),
              ),
              const SizedBox(height: 14),
              FadeSlideIn(
                delay: const Duration(milliseconds: 300),
                child: _ExploreGrid(),
              ),
              const SizedBox(height: 24),
              FadeSlideIn(
                delay: const Duration(milliseconds: 360),
                child: const SectionHeader(
                  title: 'Quick stats',
                  subtitle: 'Your last few highlights, at a glance.',
                ),
              ),
              const SizedBox(height: 14),
              FadeSlideIn(
                delay: const Duration(milliseconds: 420),
                child: _QuickStats(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _startGame(BuildContext context, Difficulty d) {
    context.read<GameProvider>().startNewGame(difficulty: d);
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => const GameScreen()));
  }
}

class _Header extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            gradient: AppColors.brandGradient,
            boxShadow: [
              BoxShadow(
                color: AppColors.ember.withValues(alpha: 0.4),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: const Icon(Icons.grid_view_rounded, color: Colors.white),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'MindGrid',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.5,
                    ),
              ),
              Text(
                'AI-assisted puzzles',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
              ),
            ],
          ),
        ),
        IconButton(
          icon: const Icon(Icons.settings_outlined),
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const SettingsScreen()),
          ),
        ),
      ],
    );
  }
}

class _SkillCard extends StatelessWidget {
  const _SkillCard({required this.skill, required this.recommended});
  final double skill;
  final Difficulty recommended;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return GlassCard(
      padding: const EdgeInsets.all(22),
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          scheme.primary.withValues(alpha: 0.18),
          scheme.secondary.withValues(alpha: 0.12),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.psychology_alt_outlined, color: scheme.primary),
              const SizedBox(width: 8),
              Text(
                'Skill index',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: scheme.onSurface,
                    ),
              ),
              const Spacer(),
              Text(
                skill.toStringAsFixed(0),
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w900,
                      color: scheme.primary,
                      letterSpacing: -1,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: (skill / 100).clamp(0, 1).toDouble(),
              minHeight: 10,
              backgroundColor: scheme.surfaceContainerHighest,
              color: scheme.primary,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Recommended: ${recommended.label}',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
          ),
        ],
      ),
    );
  }
}

class _PrimaryCta extends StatelessWidget {
  const _PrimaryCta({
    required this.onPlay,
    required this.onCustom,
    required this.recommended,
  });
  final VoidCallback onPlay;
  final VoidCallback onCustom;
  final Difficulty recommended;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          flex: 3,
          child: _GradientButton(
            label: 'Play ${recommended.label}',
            icon: Icons.play_arrow_rounded,
            onTap: onPlay,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          flex: 2,
          child: OutlinedButton.icon(
            onPressed: onCustom,
            icon: const Icon(Icons.tune_rounded),
            label: const Text('Choose'),
          ),
        ),
      ],
    );
  }
}

class _GradientButton extends StatelessWidget {
  const _GradientButton({
    required this.label,
    required this.icon,
    required this.onTap,
  });
  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Ink(
          decoration: BoxDecoration(
            gradient: AppColors.brandGradient,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: AppColors.ember.withValues(alpha: 0.45),
                blurRadius: 22,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: Colors.white),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ExploreGrid extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final items = <_ExploreItem>[
      _ExploreItem(
        title: 'Stats',
        subtitle: 'Trends & records',
        icon: Icons.insights_outlined,
        color: const Color(0xFF2DD4BF), // teal
        builder: () => const StatsScreen(),
      ),
      _ExploreItem(
        title: 'Achievements',
        subtitle: 'Badges & streaks',
        icon: Icons.emoji_events_outlined,
        color: AppColors.gold,
        builder: () => const AchievementsScreen(),
      ),
      _ExploreItem(
        title: 'How AI solves',
        subtitle: 'Learn A* & heuristics',
        icon: Icons.auto_awesome_outlined,
        color: AppColors.ember,
        builder: () => const EducationalScreen(),
      ),
      _ExploreItem(
        title: 'Difficulty',
        subtitle: '3×3, 4×4, 5×5',
        icon: Icons.tune_rounded,
        color: AppColors.jade,
        builder: () => const DifficultyScreen(),
      ),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 1.6,
      ),
      itemCount: items.length,
      itemBuilder: (_, i) => _ExploreCard(item: items[i]),
    );
  }
}

class _ExploreItem {
  _ExploreItem({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.builder,
  });
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final Widget Function() builder;
}

class _ExploreCard extends StatelessWidget {
  const _ExploreCard({required this.item});
  final _ExploreItem item;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(16),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => item.builder()),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: item.color.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(item.icon, color: item.color, size: 22),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.title,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
              Text(
                item.subtitle,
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

class _QuickStats extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final stats = context.watch<StatsProvider>().stats;
    final items = [
      ('Best score', formatNumber(stats.bestScore)),
      ('Wins', formatNumber(stats.gamesWon)),
      ('Streak', formatNumber(stats.currentStreak)),
      ('Best time',
          stats.bestTimeSeconds == 0 ? '—' : formatDuration(Duration(seconds: stats.bestTimeSeconds))),
    ];
    return GlassCard(
      padding: const EdgeInsets.all(18),
      child: Row(
        children: [
          for (var i = 0; i < items.length; i++) ...[
            Expanded(child: _MiniStat(label: items[i].$1, value: items[i].$2)),
            if (i != items.length - 1)
              Container(
                width: 1,
                height: 38,
                color: Theme.of(context).colorScheme.outlineVariant.withValues(alpha: 0.4),
              ),
          ],
        ],
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w900,
                letterSpacing: -0.5,
              ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
        ),
      ],
    );
  }
}

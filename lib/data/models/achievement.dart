import 'package:flutter/material.dart';

import 'difficulty.dart';
import 'game_stats.dart';

/// Catalog of achievements. Each achievement is a pure function of the
/// accumulated [GameStats], so unlocking is recomputed on each save —
/// keeping persisted state simple (we only persist stats, not a separate
/// unlock list).
class Achievement {
  const Achievement({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.unlocked,
    required this.progress,
  });

  final String id;
  final String title;
  final String description;
  final IconData icon;
  final bool unlocked;

  /// 0.0 → 1.0 for the progress bar shown on locked achievements.
  final double progress;
}

List<Achievement> computeAchievements(GameStats s) {
  double p(int value, int target) =>
      target == 0 ? 1 : (value / target).clamp(0, 1).toDouble();

  return [
    Achievement(
      id: 'first_win',
      title: 'First Light',
      description: 'Solve your first puzzle.',
      icon: Icons.emoji_events_outlined,
      unlocked: s.gamesWon >= 1,
      progress: p(s.gamesWon, 1),
    ),
    Achievement(
      id: 'streak_3',
      title: 'On a Roll',
      description: 'Win 3 puzzles in a row.',
      icon: Icons.local_fire_department_outlined,
      unlocked: s.longestStreak >= 3,
      progress: p(s.longestStreak, 3),
    ),
    Achievement(
      id: 'streak_10',
      title: 'Inferno',
      description: 'Reach a 10-win streak.',
      icon: Icons.whatshot_outlined,
      unlocked: s.longestStreak >= 10,
      progress: p(s.longestStreak, 10),
    ),
    Achievement(
      id: 'speed_demon',
      title: 'Speed Demon',
      description: 'Finish a puzzle in under 60 seconds.',
      icon: Icons.bolt_outlined,
      unlocked: s.bestTimeSeconds > 0 && s.bestTimeSeconds <= 60,
      progress: s.bestTimeSeconds == 0
          ? 0
          : (60 / s.bestTimeSeconds).clamp(0, 1).toDouble(),
    ),
    Achievement(
      id: 'no_hints',
      title: 'Pure Logic',
      description: 'Win 5 games without using a hint.',
      icon: Icons.psychology_outlined,
      unlocked: (s.gamesWon - (s.hintsUsed > 0 ? 1 : 0)) >= 5 &&
          s.hintsUsed == 0 &&
          s.gamesWon >= 5,
      progress: s.hintsUsed == 0 ? p(s.gamesWon, 5) : 0,
    ),
    Achievement(
      id: 'expert_win',
      title: 'Expert Mind',
      description: 'Solve an Expert-difficulty puzzle.',
      icon: Icons.workspace_premium_outlined,
      unlocked: (s.winsByDifficulty[Difficulty.expert] ?? 0) >= 1,
      progress: p(s.winsByDifficulty[Difficulty.expert] ?? 0, 1),
    ),
    Achievement(
      id: 'high_score',
      title: 'Mastermind',
      description: 'Reach a score of 5000 in a single game.',
      icon: Icons.auto_awesome_outlined,
      unlocked: s.bestScore >= 5000,
      progress: p(s.bestScore, 5000),
    ),
    Achievement(
      id: 'centurion',
      title: 'Centurion',
      description: 'Play 100 games.',
      icon: Icons.shield_outlined,
      unlocked: s.gamesPlayed >= 100,
      progress: p(s.gamesPlayed, 100),
    ),
  ];
}

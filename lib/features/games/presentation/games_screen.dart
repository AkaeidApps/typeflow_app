import 'package:flutter/material.dart';

import '../../../app/theme/typeflow_theme.dart';
import '../../../shared/widgets/feature_tile.dart';
import '../../../shared/widgets/stat_strip.dart';

class GamesScreen extends StatelessWidget {
  const GamesScreen({
    required this.gameBest,
    required this.onPlayGame,
    required this.onStartZen,
    super.key,
  });

  final int gameBest;
  final VoidCallback onPlayGame;
  final VoidCallback onStartZen;

  @override
  Widget build(BuildContext context) => ListView(
        padding: const EdgeInsets.only(top: 20, bottom: 28),
        children: [
          _buildHeader(context),
          const SizedBox(height: 24),
          FeatureTile(
            title: 'Word Dash',
            subtitle: 'Race through a stream of words',
            icon: Icons.flash_on_rounded,
            action: 'Play',
            onTap: onPlayGame,
          ),
          const SizedBox(height: 12),
          FeatureTile(
            title: 'Accuracy Arcade',
            subtitle: 'Earn points for every perfect word',
            icon: Icons.stars_rounded,
            action: 'Play',
            onTap: onPlayGame,
          ),
          const SizedBox(height: 12),
          FeatureTile(
            title: 'Zen Flow',
            subtitle: 'A calm, no-pressure typing session',
            icon: Icons.spa_rounded,
            action: 'Start',
            onTap: onStartZen,
          ),
          const SizedBox(height: 12),
          StatStrip(
            label: 'Personal best',
            value: '$gameBest points',
            detail: 'Play a round to set a score',
          ),
        ],
      );

  Widget _buildHeader(BuildContext context) {
    final theme = Theme.of(context);
    const green = TypeflowColors.green;
    return Row(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: green.withValues(alpha: .18),
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Icon(Icons.sports_esports_rounded, color: green),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Typing games',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                'Make every keystroke count. Beat your own best.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: TypeflowColors.secondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

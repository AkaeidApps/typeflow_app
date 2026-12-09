import 'package:flutter/material.dart';

import '../../../app/theme/typeflow_theme.dart';
import '../../../shared/widgets/feature_tile.dart';
import '../../../shared/widgets/stat_strip.dart';
import '../../typing_test/domain/typing_metrics.dart';

class PracticeScreen extends StatelessWidget {
  const PracticeScreen({
    required this.practiceMinutes,
    required this.metrics,
    required this.onStartSprint,
    required this.onStartRhythm,
    required this.onCustomPassage,
    super.key,
  });

  final int practiceMinutes;
  final TypingMetrics metrics;
  final VoidCallback onStartSprint;
  final VoidCallback onStartRhythm;
  final VoidCallback onCustomPassage;

  @override
  Widget build(BuildContext context) => ListView(
        padding: const EdgeInsets.only(top: 20, bottom: 28),
        children: [
          _buildHeader(context),
          const SizedBox(height: 24),
          FeatureTile(
            title: 'Accuracy sprint',
            subtitle: '60 seconds · Focus on clean keystrokes',
            icon: Icons.gps_fixed_rounded,
            action: 'Start sprint',
            onTap: onStartSprint,
          ),
          const SizedBox(height: 12),
          FeatureTile(
            title: 'Word rhythm',
            subtitle: 'Build a steady pace with common words',
            icon: Icons.speed_rounded,
            action: 'Practice now',
            onTap: onStartRhythm,
          ),
          const SizedBox(height: 12),
          FeatureTile(
            title: 'Custom passage',
            subtitle: 'Practice with text you choose',
            icon: Icons.edit_note_rounded,
            action: 'Add text',
            onTap: onCustomPassage,
          ),
          const SizedBox(height: 12),
          StatStrip(
            label: 'Today',
            value: '$practiceMinutes min',
            detail: 'Best ${metrics.wpm.toStringAsFixed(0)} WPM',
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
          child: const Icon(Icons.track_changes_rounded, color: green),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Practice your flow',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                'Short focused drills that adapt to your pace.',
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

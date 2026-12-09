import 'package:flutter/material.dart';

import '../../../app/theme/typeflow_theme.dart';
import '../../../shared/dialogs/info_dialog.dart';
import '../../../shared/widgets/feature_tile.dart';
import '../../../shared/widgets/stat_strip.dart';
import '../../keyboard_guide/presentation/keyboard_guide_dialog.dart';
import '../../settings/presentation/settings_dialog.dart';
import '../../typing_test/domain/typing_metrics.dart';

class MoreScreen extends StatelessWidget {
  const MoreScreen({
    required this.metrics,
    required this.practiceMinutes,
    required this.recentResults,
    required this.soundEnabled,
    required this.onSoundToggle,
    required this.onToggleTheme,
    super.key,
  });

  final TypingMetrics metrics;
  final int practiceMinutes;
  final List<String> recentResults;
  final bool soundEnabled;
  final ValueChanged<bool> onSoundToggle;
  final VoidCallback onToggleTheme;

  @override
  Widget build(BuildContext context) => ListView(
        padding: const EdgeInsets.only(top: 20, bottom: 28),
        children: [
          _buildHeader(context),
          const SizedBox(height: 24),
          StatStrip(
            label: 'Typing stats',
            value: '${metrics.wpm.toStringAsFixed(0)} WPM',
            detail:
                '${metrics.accuracy.toStringAsFixed(0)}% accuracy · $practiceMinutes min today',
          ),
          const SizedBox(height: 12),
          FeatureTile(
            title: 'Leaderboard',
            subtitle: 'Local weekly challenge · top typists',
            icon: Icons.emoji_events_rounded,
            action: 'View board',
            onTap: () => InfoDialog.show(
              context,
              'Weekly leaderboard',
              'Your local score: ${metrics.wpm.toStringAsFixed(0)} WPM. Sign-in and online rankings can be connected when a backend is available.',
            ),
          ),
          const SizedBox(height: 12),
          FeatureTile(
            title: 'Keyboard guide',
            subtitle: 'Home row, finger placement and shortcuts',
            icon: Icons.keyboard_alt_rounded,
            action: 'Open guide',
            onTap: () => KeyboardGuideDialog.show(context),
          ),
          const SizedBox(height: 12),
          FeatureTile(
            title: 'Test history',
            subtitle: recentResults.isEmpty
                ? 'Your completed sessions will appear here'
                : recentResults.take(3).join('  •  '),
            icon: Icons.history_rounded,
            action: 'View history',
            onTap: () => InfoDialog.show(
              context,
              'Recent sessions',
              recentResults.isEmpty
                  ? 'Complete a typing test to start your history.'
                  : recentResults
                      .asMap()
                      .entries
                      .map((entry) => '${entry.key + 1}. ${entry.value}')
                      .join('\n'),
            ),
          ),
          const SizedBox(height: 12),
          FeatureTile(
            title: 'Settings',
            subtitle: 'Sound, theme and practice preferences',
            icon: Icons.tune_rounded,
            action: 'Settings',
            onTap: () => SettingsDialog.show(
              context: context,
              soundEnabled: soundEnabled,
              onSoundToggle: onSoundToggle,
              onToggleTheme: onToggleTheme,
            ),
          ),
          const SizedBox(height: 12),
          FeatureTile(
            title: 'About & help',
            subtitle: 'FAQ, privacy and TypeFlow details',
            icon: Icons.info_outline_rounded,
            action: 'Learn more',
            onTap: () => InfoDialog.show(
              context,
              'About TypeFlow',
              'A friendly place to build typing speed, accuracy, and confidence.',
            ),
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
          child: const Icon(Icons.grid_view_rounded, color: green),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Your TypeFlow',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                'A clear view of your progress and tools.',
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

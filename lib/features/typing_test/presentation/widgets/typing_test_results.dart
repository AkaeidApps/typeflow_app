import 'package:flutter/material.dart';

import '../../../../app/theme/typeflow_theme.dart';
import '../../domain/typing_metrics.dart';

class TypingTestResults extends StatelessWidget {
  const TypingTestResults({
    required this.metrics,
    required this.onRetake,
    super.key,
  });

  final TypingMetrics metrics;
  final VoidCallback onRetake;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: const BoxDecoration(
              color: TypeflowColors.softGreen,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.check_rounded,
              color: TypeflowColors.green,
              size: 36,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Test complete',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 20),
          Wrap(
            spacing: 28,
            runSpacing: 20,
            alignment: WrapAlignment.center,
            children: [
              _resultNumber('WPM', metrics.wpm.toStringAsFixed(1)),
              _resultNumber('Gross WPM', metrics.grossWpm.toStringAsFixed(1)),
              _resultNumber('CPM', metrics.cpm.toStringAsFixed(0)),
              _resultNumber(
                'Accuracy',
                '${metrics.accuracy.toStringAsFixed(1)}%',
              ),
              _resultNumber('Errors', '${metrics.errors}'),
            ],
          ),
          const SizedBox(height: 22),
          FilledButton.icon(
            onPressed: onRetake,
            icon: const Icon(Icons.replay_rounded),
            label: const Text('Retake test'),
          ),
        ],
      ),
    );
  }

  Widget _resultNumber(String label, String value) => SizedBox(
        width: 115,
        child: Column(
          children: [
            Text(
              value,
              style: const TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.w800,
                color: TypeflowColors.green,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                color: TypeflowColors.secondary,
              ),
            ),
          ],
        ),
      );
}

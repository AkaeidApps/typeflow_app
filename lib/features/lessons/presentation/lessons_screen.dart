import 'package:flutter/material.dart';

import '../../../app/theme/typeflow_theme.dart';
import '../../../shared/widgets/feature_tile.dart';
import '../../../shared/widgets/stat_strip.dart';

class LessonsScreen extends StatelessWidget {
  const LessonsScreen({
    required this.completedLessons,
    required this.onStartLesson,
    super.key,
  });

  final int completedLessons;
  final ValueChanged<int> onStartLesson;

  static const _lessonTitles = [
    'Home row basics',
    'Reach for E and I',
    'Top row flow',
    'The bottom row',
    'Capital letters',
    'Punctuation practice',
  ];

  @override
  Widget build(BuildContext context) => ListView(
        padding: const EdgeInsets.only(top: 20, bottom: 28),
        children: [
          _buildHeader(context),
          const SizedBox(height: 24),
          StatStrip(
            label: 'Your path',
            value: '$completedLessons / 8 lessons',
            detail: 'Keep your streak alive',
          ),
          const SizedBox(height: 12),
          for (var i = 0; i < _lessonTitles.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _buildLessonTile(i),
            ),
        ],
      );

  Widget _buildLessonTile(int index) {
    final done = index < completedLessons;
    return FeatureTile(
      title: _lessonTitles[index],
      subtitle: done
          ? 'Completed · tap to practice again'
          : 'Lesson ${index + 1} · about 3 minutes',
      icon: done ? Icons.check_circle_rounded : Icons.circle_outlined,
      action: done ? 'Review' : 'Start',
      onTap: () => onStartLesson(index),
    );
  }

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
          child: const Icon(Icons.school_rounded, color: green),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Typing lessons',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                'Learn good technique one small step at a time.',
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

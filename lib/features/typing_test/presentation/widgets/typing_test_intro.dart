import 'package:flutter/material.dart';

import '../../../../app/theme/typeflow_theme.dart';

class TypingTestIntro extends StatelessWidget {
  const TypingTestIntro({required this.mobile, super.key});

  final bool mobile;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Master Your Typing Speed.',
          style: theme.textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.w800,
            height: 1.12,
            letterSpacing: -1.2,
            fontSize: mobile ? 31 : 42,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Find your rhythm. Build accuracy. Get into flow.',
          style: theme.textTheme.bodyLarge?.copyWith(
            color: TypeflowColors.secondary,
          ),
        ),
      ],
    );
  }
}

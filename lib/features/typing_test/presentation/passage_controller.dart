import 'package:flutter/material.dart';

import '../../../app/theme/typeflow_theme.dart';

class PassageController extends TextEditingController {
  PassageController({required this.target, required this.baseStyle});

  String target;
  TextStyle baseStyle;

  @override
  TextSpan buildTextSpan({
    required BuildContext context,
    TextStyle? style,
    required bool withComposing,
  }) {
    final typed = text;
    final spans = <InlineSpan>[];
    for (var i = 0; i < typed.length; i++) {
      final isCorrect = i < target.length && typed[i] == target[i];
      spans.add(
        TextSpan(
          text: typed[i],
          style: baseStyle.copyWith(
            color: isCorrect ? TypeflowColors.green : TypeflowColors.error,
            backgroundColor: !isCorrect
                ? TypeflowColors.error.withValues(alpha: .12)
                : null,
          ),
        ),
      );
    }
    if (typed.length < target.length) {
      spans.add(
        TextSpan(
          text: target.substring(typed.length),
          style: baseStyle.copyWith(
            color: TypeflowColors.secondary.withValues(alpha: .52),
          ),
        ),
      );
    }
    return TextSpan(style: style ?? baseStyle, children: spans);
  }
}

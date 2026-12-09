import 'package:flutter/material.dart';

class KeyboardGuideDialog extends StatelessWidget {
  const KeyboardGuideDialog({super.key});

  static void show(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (context) => const KeyboardGuideDialog(),
    );
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: const Text('Home row guide'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Rest your fingers lightly on the home row.'),
            SizedBox(height: 16),
            Text(
              'A  S  D  F     J  K  L  ;',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                letterSpacing: 2,
              ),
            ),
            SizedBox(height: 12),
            Text(
              'Use the index finger for F and J. Let each finger return to its home key.',
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Got it'),
          ),
        ],
      );
}

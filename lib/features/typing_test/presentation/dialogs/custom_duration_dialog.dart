import 'package:flutter/material.dart';

class CustomDurationDialog extends StatelessWidget {
  const CustomDurationDialog({super.key});

  static Future<int?> show(BuildContext context) => showDialog<int>(
        context: context,
        builder: (context) => const CustomDurationDialog(),
      );

  @override
  Widget build(BuildContext context) {
    final field = TextEditingController(text: '45');
    return AlertDialog(
      title: const Text('Custom test duration'),
      content: TextField(
        controller: field,
        autofocus: true,
        keyboardType: TextInputType.number,
        decoration: const InputDecoration(labelText: 'Seconds (5–600)'),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            final seconds = int.tryParse(field.text);
            Navigator.pop(context, seconds?.clamp(5, 600).toInt());
          },
          child: const Text('Apply'),
        ),
      ],
    );
  }
}

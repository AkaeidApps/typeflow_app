import 'package:flutter/material.dart';

class CustomPassageDialog extends StatelessWidget {
  const CustomPassageDialog({required this.initialText, super.key});

  final String initialText;

  static Future<String?> show(BuildContext context, String currentText) =>
      showDialog<String>(
        context: context,
        builder: (context) => CustomPassageDialog(initialText: currentText),
      );

  @override
  Widget build(BuildContext context) {
    final field = TextEditingController(text: initialText);
    return AlertDialog(
      title: const Text('Custom passage'),
      content: SizedBox(
        width: 520,
        child: TextField(
          controller: field,
          minLines: 5,
          maxLines: 10,
          decoration: const InputDecoration(
            hintText: 'Paste or type your practice text',
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, field.text),
          child: const Text('Use passage'),
        ),
      ],
    );
  }
}

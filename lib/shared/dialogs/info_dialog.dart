import 'package:flutter/material.dart';

class InfoDialog extends StatelessWidget {
  const InfoDialog({
    required this.title,
    required this.message,
    super.key,
  });

  final String title;
  final String message;

  static void show(BuildContext context, String title, String message) {
    showDialog<void>(
      context: context,
      builder: (context) => InfoDialog(title: title, message: message),
    );
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Done'),
          ),
        ],
      );
}

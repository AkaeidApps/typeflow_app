import 'package:flutter/material.dart';

class SettingsDialog extends StatefulWidget {
  const SettingsDialog({
    required this.soundEnabled,
    required this.onSoundToggle,
    required this.onToggleTheme,
    super.key,
  });

  final bool soundEnabled;
  final ValueChanged<bool> onSoundToggle;
  final VoidCallback onToggleTheme;

  static void show({
    required BuildContext context,
    required bool soundEnabled,
    required ValueChanged<bool> onSoundToggle,
    required VoidCallback onToggleTheme,
  }) {
    showDialog<void>(
      context: context,
      builder: (context) => SettingsDialog(
        soundEnabled: soundEnabled,
        onSoundToggle: onSoundToggle,
        onToggleTheme: onToggleTheme,
      ),
    );
  }

  @override
  State<SettingsDialog> createState() => _SettingsDialogState();
}

class _SettingsDialogState extends State<SettingsDialog> {
  late bool _sound;

  @override
  void initState() {
    super.initState();
    _sound = widget.soundEnabled;
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: const Text('Settings'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SwitchListTile(
              value: _sound,
              title: const Text('Sound effects'),
              onChanged: (value) {
                setState(() => _sound = value);
                widget.onSoundToggle(value);
              },
            ),
            ListTile(
              leading: const Icon(Icons.palette_outlined),
              title: const Text('Appearance'),
              subtitle: const Text('Toggle light / dark theme'),
              trailing: const Icon(Icons.swap_horiz_rounded),
              onTap: widget.onToggleTheme,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Done'),
          ),
        ],
      );
}

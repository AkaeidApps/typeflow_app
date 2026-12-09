import 'package:flutter/material.dart';

import '../../app/theme/typeflow_theme.dart';

class AppHeader extends StatelessWidget {
  const AppHeader({
    required this.onToggleTheme,
    required this.mobile,
    super.key,
  });

  final VoidCallback onToggleTheme;
  final bool mobile;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const green = TypeflowColors.green;

    return Padding(
      padding: const EdgeInsets.only(top: 14, bottom: 12),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: green,
              borderRadius: BorderRadius.circular(13),
            ),
            child: const Icon(
              Icons.keyboard_alt_rounded,
              color: TypeflowColors.ink,
              size: 23,
            ),
          ),
          const SizedBox(width: 10),
          Text(
            'TypeFlow',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
              letterSpacing: -.5,
            ),
          ),
          if (!mobile) ...[
            const SizedBox(width: 32),
            _navLabel('Typing test', active: true),
          ],
          const Spacer(),
          IconButton(
            tooltip: 'Toggle light and dark theme',
            onPressed: onToggleTheme,
            icon: Icon(
              theme.brightness == Brightness.dark
                  ? Icons.light_mode_outlined
                  : Icons.dark_mode_outlined,
            ),
          ),
        ],
      ),
    );
  }

  Widget _navLabel(String text, {required bool active}) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 12),
    child: Text(
      text,
      style: TextStyle(
        fontSize: 13,
        fontWeight: active ? FontWeight.w700 : FontWeight.w500,
        color: active ? TypeflowColors.green : TypeflowColors.secondary,
      ),
    ),
  );
}

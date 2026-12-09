import 'package:flutter/material.dart';

import '../../../app/theme/typeflow_theme.dart';
import '../domain/test_options.dart';
import '../domain/typing_metrics.dart';
import 'dialogs/custom_duration_dialog.dart';
import 'passage_controller.dart';
import 'widgets/typing_test_intro.dart';
import 'widgets/typing_test_results.dart';

class TypingTestScreen extends StatelessWidget {
  const TypingTestScreen({
    required this.mobile,
    required this.loaded,
    required this.finished,
    required this.mode,
    required this.difficulty,
    required this.duration,
    required this.remainingSeconds,
    required this.metrics,
    required this.target,
    required this.controller,
    required this.focusNode,
    required this.isRunning,
    required this.durations,
    required this.onModeChanged,
    required this.onDifficultyChanged,
    required this.onDurationChanged,
    required this.onNewTest,
    required this.onTextChanged,
    required this.onCustomTextEdit,
    super.key,
  });

  final bool mobile;
  final bool loaded;
  final bool finished;
  final TestMode mode;
  final TestDifficulty difficulty;
  final int duration;
  final int remainingSeconds;
  final TypingMetrics metrics;
  final String target;
  final PassageController controller;
  final FocusNode focusNode;
  final bool isRunning;
  final List<int> durations;

  final ValueChanged<TestMode> onModeChanged;
  final ValueChanged<TestDifficulty> onDifficultyChanged;
  final ValueChanged<int> onDurationChanged;
  final VoidCallback onNewTest;
  final ValueChanged<String> onTextChanged;
  final VoidCallback onCustomTextEdit;

  static const _green = TypeflowColors.green;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.only(top: 30, bottom: 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TypingTestIntro(mobile: mobile),
          const SizedBox(height: 28),
          _buildTestCard(theme, context),
          const SizedBox(height: 20),
          _buildFooterHint(theme),
        ],
      ),
    );
  }

  Widget _buildTestCard(ThemeData theme, BuildContext context) {
    controller.baseStyle = TextStyle(
      fontSize: mobile ? 19 : 23,
      height: 1.85,
      letterSpacing: .2,
      fontFamily: 'monospace',
    );
    return Container(
      padding: EdgeInsets.all(mobile ? 17 : 25),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: theme.dividerColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(
              alpha: theme.brightness == Brightness.dark ? .08 : .035,
            ),
            blurRadius: 32,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            runSpacing: 10,
            spacing: 12,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Wrap(
                spacing: 7,
                runSpacing: 7,
                children: [
                  for (final m in TestMode.values) _buildModeChip(m),
                ],
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButton<TestDifficulty>(
                    value: difficulty,
                    underline: const SizedBox.shrink(),
                    borderRadius: BorderRadius.circular(14),
                    items: [
                      for (final d in TestDifficulty.values)
                        DropdownMenuItem(
                          value: d,
                          child: Text(_label(d.name)),
                        ),
                    ],
                    onChanged: (value) {
                      if (value != null) onDifficultyChanged(value);
                    },
                  ),
                  IconButton(
                    tooltip: 'New passage',
                    onPressed: onNewTest,
                    icon: const Icon(Icons.refresh_rounded),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 22),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              for (final seconds in durations)
                _buildDurationChip(
                  '$seconds s',
                  selected: duration == seconds,
                  onTap: () => onDurationChanged(seconds),
                ),
              _buildDurationChip(
                durations.contains(duration) ? 'Custom' : '$duration s',
                selected: !durations.contains(duration),
                onTap: () async {
                  final custom = await CustomDurationDialog.show(context);
                  if (custom != null) onDurationChanged(custom);
                },
              ),
            ],
          ),
          const SizedBox(height: 22),
          if (finished)
            TypingTestResults(metrics: metrics, onRetake: onNewTest)
          else ...[
            Row(
              children: [
                _metric('TIME', '$remainingSeconds', 'seconds'),
                _metric('WPM', metrics.wpm.toStringAsFixed(0), 'net speed'),
                _metric(
                  'ACCURACY',
                  '${metrics.accuracy.toStringAsFixed(0)}%',
                  'correct',
                ),
                if (!mobile)
                  _metric('ERRORS', '${metrics.errors}', 'characters'),
              ],
            ),
            const SizedBox(height: 18),
            Container(
              constraints: const BoxConstraints(minHeight: 224),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
              decoration: BoxDecoration(
                color: theme.scaffoldBackgroundColor,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: theme.dividerColor.withValues(alpha: .7),
                ),
              ),
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => focusNode.requestFocus(),
                child: Stack(
                  children: [
                    TextField(
                      controller: controller,
                      focusNode: focusNode,
                      readOnly: finished,
                      autofocus: false,
                      maxLines: null,
                      keyboardType: TextInputType.text,
                      textCapitalization: TextCapitalization.none,
                      autocorrect: false,
                      enableSuggestions: false,
                      showCursor: true,
                      cursorColor: _green,
                      style: TextStyle(
                        fontSize: mobile ? 19 : 23,
                        height: 1.85,
                        letterSpacing: .2,
                        color: theme.colorScheme.onSurface,
                      ),
                      decoration: const InputDecoration(
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        filled: false,
                        contentPadding: EdgeInsets.zero,
                      ),
                      onChanged: onTextChanged,
                    ),
                    if (!loaded)
                      const Positioned.fill(
                        child: Center(
                          child: CircularProgressIndicator(color: _green),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Icon(
                  Icons.keyboard_command_key_rounded,
                  size: 16,
                  color: TypeflowColors.secondary.withValues(alpha: .8),
                ),
                const SizedBox(width: 7),
                Expanded(
                  child: Text(
                    isRunning
                        ? 'Keep going — your time is running.'
                        : 'Click the passage and type to begin. Backspace works as usual.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: TypeflowColors.secondary,
                    ),
                  ),
                ),
                Text(
                  '${controller.text.length}/${target.length}',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: TypeflowColors.secondary,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildModeChip(TestMode m) {
    final selected = mode == m;
    return ActionChip(
      label: Text(_label(m.name)),
      onPressed: () {
        if (m == TestMode.custom) {
          onCustomTextEdit();
        } else {
          onModeChanged(m);
        }
      },
      backgroundColor: selected ? TypeflowColors.softGreen : Colors.transparent,
      side: BorderSide(
        color: selected ? _green.withValues(alpha: .6) : TypeflowColors.border,
      ),
      labelStyle: TextStyle(
        fontSize: 12,
        fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
        color: selected ? TypeflowColors.ink : TypeflowColors.secondary,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(11)),
      visualDensity: VisualDensity.compact,
    );
  }

  Widget _buildDurationChip(
    String label, {
    required bool selected,
    required VoidCallback onTap,
  }) =>
      InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
          decoration: BoxDecoration(
            color: selected ? _green : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: selected ? _green : TypeflowColors.border,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: selected ? TypeflowColors.ink : TypeflowColors.secondary,
            ),
          ),
        ),
      );

  Widget _metric(String label, String value, String caption) => Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 10,
                letterSpacing: 1.1,
                fontWeight: FontWeight.w800,
                color: TypeflowColors.secondary,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              value,
              style: const TextStyle(
                fontSize: 27,
                fontWeight: FontWeight.w800,
                letterSpacing: -1.1,
              ),
            ),
            Text(
              caption,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 10,
                color: TypeflowColors.secondary,
              ),
            ),
          ],
        ),
      );

  Widget _buildFooterHint(ThemeData theme) => Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.bolt_rounded,
            size: 16,
            color: TypeflowColors.green,
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              'Small, steady practice builds lasting speed.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: TypeflowColors.secondary,
              ),
            ),
          ),
        ],
      );

  String _label(String value) => value[0].toUpperCase() + value.substring(1);
}

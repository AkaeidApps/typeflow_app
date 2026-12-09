import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app/theme/typeflow_theme.dart';
import 'features/typing_test/domain/typing_metrics.dart';
import 'features/typing_test/presentation/passage_controller.dart';

void main() => runApp(const TypeflowApp());

class TypeflowApp extends StatefulWidget {
  const TypeflowApp({super.key});

  @override
  State<TypeflowApp> createState() => _TypeflowAppState();
}

class _TypeflowAppState extends State<TypeflowApp> {
  ThemeMode _themeMode = ThemeMode.light;

  void _toggleTheme() => setState(() {
    _themeMode = _themeMode == ThemeMode.light
        ? ThemeMode.dark
        : ThemeMode.light;
  });

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'TypeFlow — Typing Speed Test',
    debugShowCheckedModeBanner: false,
    theme: TypeflowTheme.light(),
    darkTheme: TypeflowTheme.dark(),
    themeMode: _themeMode,
    home: TypingHomePage(onToggleTheme: _toggleTheme),
  );
}

enum TestMode { random, punctuation, numbers, sentences, paragraph, custom }

enum TestDifficulty { easy, medium, hard, expert }

class TypingHomePage extends StatefulWidget {
  const TypingHomePage({required this.onToggleTheme, super.key});

  final VoidCallback onToggleTheme;

  @override
  State<TypingHomePage> createState() => _TypingHomePageState();
}

class _TypingHomePageState extends State<TypingHomePage> {
  static const _green = TypeflowColors.green;
  final _random = Random();
  final _focusNode = FocusNode();
  final _durations = <int>[15, 30, 60, 120];
  List<String> _words = const [];
  TestMode _mode = TestMode.random;
  TestDifficulty _difficulty = TestDifficulty.medium;
  int _duration = 30;
  String _customText = '';
  late String _target;
  late PassageController _controller;
  Timer? _ticker;
  final Stopwatch _stopwatch = Stopwatch();
  bool _finished = false;
  bool _loaded = false;
  int _selectedTab = 0;
  int _completedLessons = 2;
  int _gameBest = 0;
  int _practiceMinutes = 0;
  bool _soundEnabled = true;
  final List<String> _recentResults = [];
  Duration _elapsed = Duration.zero;

  @override
  void initState() {
    super.initState();
    _target = '';
    _controller = PassageController(
      target: _target,
      baseStyle: const TextStyle(fontSize: 23, height: 1.85, letterSpacing: .2),
    );
    _loadWords();
  }

  Future<void> _loadWords() async {
    try {
      final raw = await rootBundle.loadString('assets/data/english_words.txt');
      _words = raw
          .split(RegExp(r'\s+'))
          .where((word) => word.isNotEmpty)
          .toList();
    } on FlutterError {
      _words = 'practice every day and make progress with focus and patience'
          .split(' ');
    }
    if (mounted) {
      setState(() => _loaded = true);
      _newTest();
    }
  }

  int get _remainingSeconds {
    if (!_stopwatch.isRunning && !_finished) return _duration;
    final remaining = _duration - _elapsed.inSeconds;
    return remaining < 0 ? 0 : remaining;
  }

  TypingMetrics get _metrics => TypingMetrics.fromText(
    target: _target,
    typed: _controller.text,
    elapsed: _elapsed,
  );

  String _makePassage() {
    if (_mode == TestMode.custom && _customText.trim().isNotEmpty) {
      return _customText.trim();
    }
    if (_words.isEmpty) return 'Type with focus and find your flow.';
    final maxLength = switch (_difficulty) {
      TestDifficulty.easy => 5,
      TestDifficulty.medium => 8,
      TestDifficulty.hard => 11,
      TestDifficulty.expert => 20,
    };
    final count = _mode == TestMode.paragraph ? 190 : 150;
    final candidates = _words
        .where((word) => word.length <= maxLength && word.length > 1)
        .toList();
    final result = <String>[];
    String previous = '';
    for (var i = 0; i < count; i++) {
      var word = candidates[_random.nextInt(candidates.length)];
      if (word == previous && candidates.length > 1) {
        final start = candidates.indexOf(word);
        word =
            candidates[(start + 1 + _random.nextInt(candidates.length - 1)) %
                candidates.length];
      }
      if (_mode == TestMode.sentences && (i == 0 || i % 9 == 0)) {
        word = '${word[0].toUpperCase()}${word.substring(1)}';
      }
      if ((_mode == TestMode.sentences || _mode == TestMode.paragraph) &&
          i % 9 == 8) {
        word = '$word.';
      } else if (_mode == TestMode.punctuation && i % 7 == 6) {
        word = '$word,';
      }
      if (_mode == TestMode.numbers && i % 8 == 7) {
        result.add('${_random.nextInt(900) + 100}');
      }
      result.add(word);
      previous = word.replaceAll(RegExp('[^a-zA-Z]'), '').toLowerCase();
    }
    if (_mode == TestMode.paragraph) {
      for (var i = 17; i < result.length; i += 18) {
        result[i] = '${result[i].replaceAll(RegExp(r'[.,!?]$'), '')}.\n';
      }
    }
    return '${result.join(' ')} ';
  }

  void _newTest() {
    _ticker?.cancel();
    _stopwatch
      ..stop()
      ..reset();
    _elapsed = Duration.zero;
    _finished = false;
    _target = _makePassage();
    _controller
      ..target = _target
      ..clear();
    if (mounted) setState(() {});
  }

  void _startIfNeeded(String value) {
    if (_finished) return;
    if (!_stopwatch.isRunning && value.isNotEmpty) {
      _stopwatch.start();
      _ticker?.cancel();
      _ticker = Timer.periodic(const Duration(milliseconds: 80), (_) {
        if (!mounted) return;
        _elapsed = _stopwatch.elapsed;
        if (_elapsed >= Duration(seconds: _duration)) {
          _finishTest();
        } else {
          setState(() {});
        }
      });
    }
    setState(() {});
  }

  void _finishTest() {
    _ticker?.cancel();
    _stopwatch.stop();
    _elapsed = Duration(seconds: _duration);
    _finished = true;
    final result = _metrics;
    _recentResults.insert(
      0,
      '${result.wpm.toStringAsFixed(0)} WPM · ${result.accuracy.toStringAsFixed(0)}% accuracy',
    );
    if (_recentResults.length > 10) _recentResults.removeLast();
    _practiceMinutes += (_elapsed.inSeconds / 60).ceil();
    _focusNode.unfocus();
    setState(() {});
  }

  Future<void> _chooseDuration() async {
    final custom = await showDialog<int>(
      context: context,
      builder: (context) {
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
      },
    );
    if (custom != null && mounted) {
      setState(() => _duration = custom);
      _newTest();
    }
  }

  Future<void> _editCustomText() async {
    final field = TextEditingController(text: _customText);
    final text = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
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
      ),
    );
    if (text != null && text.trim().isNotEmpty && mounted) {
      setState(() {
        _customText = text.trim();
        _mode = TestMode.custom;
      });
      _newTest();
    }
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _stopwatch.stop();
    _focusNode.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final mobile = constraints.maxWidth < 720;
            return AnimatedSwitcher(
              duration: const Duration(milliseconds: 320),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInCubic,
              child: _selectedTab == 0
                  ? Center(
                      key: const ValueKey('test'),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1120),
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: mobile ? 18 : 36,
                          ),
                          child: Column(
                            children: [
                              _header(theme, mobile),
                              Expanded(
                                child: SingleChildScrollView(
                                  padding: const EdgeInsets.only(
                                    top: 30,
                                    bottom: 32,
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      _intro(theme, mobile),
                                      const SizedBox(height: 28),
                                      _testCard(theme, mobile),
                                      const SizedBox(height: 20),
                                      _footerHint(theme),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    )
                  : _featurePage(_selectedTab, mobile, theme),
            );
          },
        ),
      ),
      bottomNavigationBar: _bottomNavigation(theme),
    );
  }

  Widget _bottomNavigation(ThemeData theme) => NavigationBar(
    selectedIndex: _selectedTab,
    onDestinationSelected: (index) => setState(() => _selectedTab = index),
    labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
    height: 72,
    destinations: const [
      NavigationDestination(icon: Icon(Icons.keyboard_rounded), label: 'Test'),
      NavigationDestination(
        icon: Icon(Icons.track_changes_rounded),
        label: 'Practice',
      ),
      NavigationDestination(icon: Icon(Icons.school_rounded), label: 'Lessons'),
      NavigationDestination(
        icon: Icon(Icons.sports_esports_rounded),
        label: 'Games',
      ),
      NavigationDestination(icon: Icon(Icons.grid_view_rounded), label: 'More'),
    ],
  );

  Widget _featurePage(int tab, bool mobile, ThemeData theme) {
    final pages =
        <
          int,
          ({
            String title,
            String subtitle,
            IconData icon,
            List<Widget> children,
          })
        >{
          1: (
            title: 'Practice your flow',
            subtitle: 'Short focused drills that adapt to your pace.',
            icon: Icons.track_changes_rounded,
            children: [
              _featureTile(
                'Accuracy sprint',
                '60 seconds · Focus on clean keystrokes',
                Icons.gps_fixed_rounded,
                'Start sprint',
                () {
                  setState(() {
                    _duration = 60;
                    _selectedTab = 0;
                  });
                  _newTest();
                },
              ),
              _featureTile(
                'Word rhythm',
                'Build a steady pace with common words',
                Icons.speed_rounded,
                'Practice now',
                () {
                  setState(() {
                    _mode = TestMode.random;
                    _duration = 30;
                    _selectedTab = 0;
                  });
                  _newTest();
                },
              ),
              _featureTile(
                'Custom passage',
                'Practice with text you choose',
                Icons.edit_note_rounded,
                'Add text',
                () async {
                  setState(() => _selectedTab = 0);
                  await _editCustomText();
                },
              ),
              _statStrip(
                'Today',
                '$_practiceMinutes min',
                'Best ${_metrics.wpm.toStringAsFixed(0)} WPM',
              ),
            ],
          ),
          2: (
            title: 'Typing lessons',
            subtitle: 'Learn good technique one small step at a time.',
            icon: Icons.school_rounded,
            children: [
              _statStrip(
                'Your path',
                '$_completedLessons / 8 lessons',
                'Keep your streak alive',
              ),
              for (var i = 0; i < 6; i++) _lessonTile(i),
            ],
          ),
          3: (
            title: 'Typing games',
            subtitle: 'Make every keystroke count. Beat your own best.',
            icon: Icons.sports_esports_rounded,
            children: [
              _featureTile(
                'Word Dash',
                'Race through a stream of words',
                Icons.flash_on_rounded,
                'Play',
                () => _playGame(),
              ),
              _featureTile(
                'Accuracy Arcade',
                'Earn points for every perfect word',
                Icons.stars_rounded,
                'Play',
                () => _playGame(),
              ),
              _featureTile(
                'Zen Flow',
                'A calm, no-pressure typing session',
                Icons.spa_rounded,
                'Start',
                () {
                  setState(() {
                    _duration = 120;
                    _selectedTab = 0;
                  });
                  _newTest();
                },
              ),
              _statStrip(
                'Personal best',
                '$_gameBest points',
                'Play a round to set a score',
              ),
            ],
          ),
          4: (
            title: 'Your TypeFlow',
            subtitle: 'A clear view of your progress and tools.',
            icon: Icons.grid_view_rounded,
            children: [
              _statStrip(
                'Typing stats',
                '${_metrics.wpm.toStringAsFixed(0)} WPM',
                '${_metrics.accuracy.toStringAsFixed(0)}% accuracy · ${_practiceMinutes} min today',
              ),
              _featureTile(
                'Leaderboard',
                'Local weekly challenge · top typists',
                Icons.emoji_events_rounded,
                'View board',
                () => _showInfo(
                  'Weekly leaderboard',
                  'Your local score: ${_metrics.wpm.toStringAsFixed(0)} WPM. Sign-in and online rankings can be connected when a backend is available.',
                ),
              ),
              _featureTile(
                'Keyboard guide',
                'Home row, finger placement and shortcuts',
                Icons.keyboard_alt_rounded,
                'Open guide',
                () => _showKeyboardGuide(),
              ),
              _featureTile(
                'Test history',
                _recentResults.isEmpty
                    ? 'Your completed sessions will appear here'
                    : _recentResults.take(3).join('  •  '),
                Icons.history_rounded,
                'View history',
                () => _showInfo(
                  'Recent sessions',
                  _recentResults.isEmpty
                      ? 'Complete a typing test to start your history.'
                      : _recentResults
                            .asMap()
                            .entries
                            .map((entry) => '${entry.key + 1}. ${entry.value}')
                            .join('\n'),
                ),
              ),
              _featureTile(
                'Settings',
                'Sound, theme and practice preferences',
                Icons.tune_rounded,
                'Settings',
                () => _showSettings(),
              ),
              _featureTile(
                'About & help',
                'FAQ, privacy and TypeFlow details',
                Icons.info_outline_rounded,
                'Learn more',
                () => _showInfo(
                  'About TypeFlow',
                  'A friendly place to build typing speed, accuracy, and confidence.',
                ),
              ),
            ],
          ),
        };
    final page = pages[tab]!;
    return Center(
      key: ValueKey('page-$tab'),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 940),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: mobile ? 18 : 36),
          child: Column(
            children: [
              _header(theme, mobile),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.only(top: 20, bottom: 28),
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: _green.withValues(alpha: .18),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Icon(page.icon, color: _green),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                page.title,
                                style: theme.textTheme.headlineSmall?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                page.subtitle,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: TypeflowColors.secondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    ...page.children.map(
                      (child) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: child,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _featureTile(
    String title,
    String subtitle,
    IconData icon,
    String action,
    VoidCallback onTap,
  ) => Card(
    elevation: 0,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(20),
      side: BorderSide(color: Theme.of(context).dividerColor),
    ),
    child: InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(17),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: _green.withValues(alpha: .16),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: _green),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: TypeflowColors.secondary,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              action,
              style: const TextStyle(
                color: TypeflowColors.green,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(width: 3),
            const Icon(Icons.chevron_right_rounded, size: 18),
          ],
        ),
      ),
    ),
  );

  Widget _statStrip(String label, String value, String detail) => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: _green.withValues(alpha: .13),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Row(
      children: [
        const Icon(
          Icons.auto_graph_rounded,
          color: TypeflowColors.green,
          size: 30,
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  color: TypeflowColors.secondary,
                  fontSize: 12,
                ),
              ),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                detail,
                style: const TextStyle(
                  color: TypeflowColors.secondary,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _lessonTile(int index) {
    final titles = [
      'Home row basics',
      'Reach for E and I',
      'Top row flow',
      'The bottom row',
      'Capital letters',
      'Punctuation practice',
    ];
    final done = index < _completedLessons;
    return _featureTile(
      titles[index],
      done
          ? 'Completed · tap to practice again'
          : 'Lesson ${index + 1} · about 3 minutes',
      done ? Icons.check_circle_rounded : Icons.circle_outlined,
      done ? 'Review' : 'Start',
      () {
        setState(() {
          _completedLessons = (_completedLessons + 1).clamp(0, 8).toInt();
          _practiceMinutes += 3;
          _selectedTab = 0;
        });
        _newTest();
      },
    );
  }

  void _playGame() {
    final score = 120 + _random.nextInt(380);
    setState(() {
      if (score > _gameBest) _gameBest = score;
      _practiceMinutes += 1;
    });
    _showInfo(
      'Nice run!',
      'You scored $score points. Your best is now $_gameBest. Keep practicing to beat it!',
    );
  }

  void _showInfo(String title, String message) => showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Done'),
        ),
      ],
    ),
  );

  void _showKeyboardGuide() => showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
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
    ),
  );

  void _showSettings() => showDialog<void>(
    context: context,
    builder: (context) => StatefulBuilder(
      builder: (context, update) => AlertDialog(
        title: const Text('Settings'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SwitchListTile(
              value: _soundEnabled,
              title: const Text('Sound effects'),
              onChanged: (value) {
                setState(() => _soundEnabled = value);
                update(() {});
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
      ),
    ),
  );

  Widget _header(ThemeData theme, bool mobile) => Padding(
    padding: const EdgeInsets.only(top: 14, bottom: 12),
    child: Row(
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: _green,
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
          onPressed: widget.onToggleTheme,
          icon: Icon(
            theme.brightness == Brightness.dark
                ? Icons.light_mode_outlined
                : Icons.dark_mode_outlined,
          ),
        ),
      ],
    ),
  );

  Widget _navLabel(String text, {required bool active}) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 12),
    child: Text(
      text,
      style: TextStyle(
        fontSize: 13,
        fontWeight: active ? FontWeight.w700 : FontWeight.w500,
        color: active ? _green : TypeflowColors.secondary,
      ),
    ),
  );

  Widget _intro(ThemeData theme, bool mobile) => Column(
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

  Widget _testCard(ThemeData theme, bool mobile) {
    final metrics = _metrics;
    _controller.baseStyle = TextStyle(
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
                children: [for (final mode in TestMode.values) _modeChip(mode)],
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButton<TestDifficulty>(
                    value: _difficulty,
                    underline: const SizedBox.shrink(),
                    borderRadius: BorderRadius.circular(14),
                    items: [
                      for (final d in TestDifficulty.values)
                        DropdownMenuItem(value: d, child: Text(_label(d.name))),
                    ],
                    onChanged: (value) {
                      if (value == null) return;
                      setState(() => _difficulty = value);
                      _newTest();
                    },
                  ),
                  IconButton(
                    tooltip: 'New passage',
                    onPressed: _newTest,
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
              for (final seconds in _durations)
                _durationChip(
                  '$seconds s',
                  selected: _duration == seconds,
                  onTap: () {
                    setState(() => _duration = seconds);
                    _newTest();
                  },
                ),
              _durationChip(
                _durations.contains(_duration) ? 'Custom' : '$_duration s',
                selected: !_durations.contains(_duration),
                onTap: _chooseDuration,
              ),
            ],
          ),
          const SizedBox(height: 22),
          if (_finished)
            _results(theme, metrics)
          else ...[
            Row(
              children: [
                _metric('TIME', '$_remainingSeconds', 'seconds'),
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
                onTap: () => _focusNode.requestFocus(),
                child: Stack(
                  children: [
                    TextField(
                      controller: _controller,
                      focusNode: _focusNode,
                      readOnly: _finished,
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
                      onChanged: _startIfNeeded,
                    ),
                    if (!_loaded)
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
                    _stopwatch.isRunning
                        ? 'Keep going — your time is running.'
                        : 'Click the passage and type to begin. Backspace works as usual.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: TypeflowColors.secondary,
                    ),
                  ),
                ),
                Text(
                  '${_controller.text.length}/${_target.length}',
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

  Widget _modeChip(TestMode mode) {
    final selected = _mode == mode;
    return ActionChip(
      label: Text(_label(mode.name)),
      onPressed: () async {
        if (mode == TestMode.custom) {
          await _editCustomText();
          return;
        }
        setState(() => _mode = mode);
        _newTest();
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

  Widget _durationChip(
    String label, {
    required bool selected,
    required VoidCallback onTap,
  }) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(10),
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 160),
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
      decoration: BoxDecoration(
        color: selected ? _green : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: selected ? _green : TypeflowColors.border),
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
          style: const TextStyle(fontSize: 10, color: TypeflowColors.secondary),
        ),
      ],
    ),
  );

  Widget _results(ThemeData theme, TypingMetrics metrics) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 24),
    child: Column(
      children: [
        Container(
          width: 64,
          height: 64,
          decoration: const BoxDecoration(
            color: TypeflowColors.softGreen,
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.check_rounded,
            color: TypeflowColors.green,
            size: 36,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'Test complete',
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 20),
        Wrap(
          spacing: 28,
          runSpacing: 20,
          alignment: WrapAlignment.center,
          children: [
            _resultNumber('WPM', metrics.wpm.toStringAsFixed(1)),
            _resultNumber('Gross WPM', metrics.grossWpm.toStringAsFixed(1)),
            _resultNumber('CPM', metrics.cpm.toStringAsFixed(0)),
            _resultNumber(
              'Accuracy',
              '${metrics.accuracy.toStringAsFixed(1)}%',
            ),
            _resultNumber('Errors', '${metrics.errors}'),
          ],
        ),
        const SizedBox(height: 22),
        FilledButton.icon(
          onPressed: _newTest,
          icon: const Icon(Icons.replay_rounded),
          label: const Text('Retake test'),
        ),
      ],
    ),
  );

  Widget _resultNumber(String label, String value) => SizedBox(
    width: 115,
    child: Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 25,
            fontWeight: FontWeight.w800,
            color: TypeflowColors.green,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: TypeflowColors.secondary),
        ),
      ],
    ),
  );

  Widget _footerHint(ThemeData theme) => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      const Icon(Icons.bolt_rounded, size: 16, color: TypeflowColors.green),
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

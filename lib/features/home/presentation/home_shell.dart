import 'dart:async';

import 'package:flutter/material.dart';

import '../../../shared/dialogs/info_dialog.dart';
import '../../../shared/widgets/app_header.dart';
import '../../games/presentation/games_screen.dart';
import '../../lessons/presentation/lessons_screen.dart';
import '../../more/presentation/more_screen.dart';
import '../../practice/presentation/practice_screen.dart';
import '../../typing_test/data/word_repository.dart';
import '../../typing_test/domain/test_options.dart';
import '../../typing_test/domain/typing_metrics.dart';
import '../../typing_test/presentation/dialogs/custom_passage_dialog.dart';
import '../../typing_test/presentation/passage_controller.dart';
import '../../typing_test/presentation/typing_test_screen.dart';

class TypingHomePage extends StatefulWidget {
  const TypingHomePage({required this.onToggleTheme, super.key});

  final VoidCallback onToggleTheme;

  @override
  State<TypingHomePage> createState() => _TypingHomePageState();
}

class _TypingHomePageState extends State<TypingHomePage> {
  final WordRepository _wordRepository = WordRepository();
  final FocusNode _focusNode = FocusNode();
  final List<int> _durations = const [15, 30, 60, 120];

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
    _initRepository();
  }

  Future<void> _initRepository() async {
    await _wordRepository.loadWords();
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

  void _newTest() {
    _ticker?.cancel();
    _stopwatch
      ..stop()
      ..reset();
    _elapsed = Duration.zero;
    _finished = false;
    _target = _wordRepository.generatePassage(
      mode: _mode,
      difficulty: _difficulty,
      customText: _customText,
    );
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

  Future<void> _editCustomText() async {
    final text = await CustomPassageDialog.show(context, _customText);
    if (text != null && text.trim().isNotEmpty && mounted) {
      setState(() {
        _customText = text.trim();
        _mode = TestMode.custom;
      });
      _newTest();
    }
  }

  void _playGame() {
    final score = 120 + (DateTime.now().millisecondsSinceEpoch % 380);
    setState(() {
      if (score > _gameBest) _gameBest = score;
      _practiceMinutes += 1;
    });
    InfoDialog.show(
      context,
      'Nice run!',
      'You scored $score points. Your best is now $_gameBest. Keep practicing to beat it!',
    );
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
                              AppHeader(
                                onToggleTheme: widget.onToggleTheme,
                                mobile: mobile,
                              ),
                              Expanded(
                                child: TypingTestScreen(
                                  mobile: mobile,
                                  loaded: _loaded,
                                  finished: _finished,
                                  mode: _mode,
                                  difficulty: _difficulty,
                                  duration: _duration,
                                  remainingSeconds: _remainingSeconds,
                                  metrics: _metrics,
                                  target: _target,
                                  controller: _controller,
                                  focusNode: _focusNode,
                                  isRunning: _stopwatch.isRunning,
                                  durations: _durations,
                                  onModeChanged: (m) {
                                    setState(() => _mode = m);
                                    _newTest();
                                  },
                                  onDifficultyChanged: (d) {
                                    setState(() => _difficulty = d);
                                    _newTest();
                                  },
                                  onDurationChanged: (d) {
                                    setState(() => _duration = d);
                                    _newTest();
                                  },
                                  onNewTest: _newTest,
                                  onTextChanged: _startIfNeeded,
                                  onCustomTextEdit: _editCustomText,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    )
                  : _buildFeaturePage(_selectedTab, mobile, theme),
            );
          },
        ),
      ),
      bottomNavigationBar: _buildBottomNavigation(),
    );
  }

  Widget _buildBottomNavigation() => NavigationBar(
        selectedIndex: _selectedTab,
        onDestinationSelected: (index) => setState(() => _selectedTab = index),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        height: 72,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.keyboard_rounded),
            label: 'Test',
          ),
          NavigationDestination(
            icon: Icon(Icons.track_changes_rounded),
            label: 'Practice',
          ),
          NavigationDestination(
            icon: Icon(Icons.school_rounded),
            label: 'Lessons',
          ),
          NavigationDestination(
            icon: Icon(Icons.sports_esports_rounded),
            label: 'Games',
          ),
          NavigationDestination(
            icon: Icon(Icons.grid_view_rounded),
            label: 'More',
          ),
        ],
      );

  Widget _buildFeaturePage(int tab, bool mobile, ThemeData theme) {
    Widget content;
    switch (tab) {
      case 1:
        content = PracticeScreen(
          practiceMinutes: _practiceMinutes,
          metrics: _metrics,
          onStartSprint: () {
            setState(() {
              _duration = 60;
              _selectedTab = 0;
            });
            _newTest();
          },
          onStartRhythm: () {
            setState(() {
              _mode = TestMode.random;
              _duration = 30;
              _selectedTab = 0;
            });
            _newTest();
          },
          onCustomPassage: () async {
            setState(() => _selectedTab = 0);
            await _editCustomText();
          },
        );
        break;
      case 2:
        content = LessonsScreen(
          completedLessons: _completedLessons,
          onStartLesson: (index) {
            setState(() {
              _completedLessons = (_completedLessons + 1).clamp(0, 8).toInt();
              _practiceMinutes += 3;
              _selectedTab = 0;
            });
            _newTest();
          },
        );
        break;
      case 3:
        content = GamesScreen(
          gameBest: _gameBest,
          onPlayGame: _playGame,
          onStartZen: () {
            setState(() {
              _duration = 120;
              _selectedTab = 0;
            });
            _newTest();
          },
        );
        break;
      case 4:
      default:
        content = MoreScreen(
          metrics: _metrics,
          practiceMinutes: _practiceMinutes,
          recentResults: _recentResults,
          soundEnabled: _soundEnabled,
          onSoundToggle: (val) => setState(() => _soundEnabled = val),
          onToggleTheme: widget.onToggleTheme,
        );
        break;
    }

    return Center(
      key: ValueKey('page-$tab'),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 940),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: mobile ? 18 : 36),
          child: Column(
            children: [
              AppHeader(
                onToggleTheme: widget.onToggleTheme,
                mobile: mobile,
              ),
              Expanded(child: content),
            ],
          ),
        ),
      ),
    );
  }
}

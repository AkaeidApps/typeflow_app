import 'dart:math';

import 'package:flutter/services.dart';

import '../domain/test_options.dart';

class WordRepository {
  WordRepository({Random? random}) : _random = random ?? Random();

  final Random _random;
  List<String> _words = const [];
  bool _loaded = false;

  bool get isLoaded => _loaded;

  Future<void> loadWords() async {
    try {
      final raw = await rootBundle.loadString('assets/data/english_words.txt');
      _words = raw
          .split(RegExp(r'\s+'))
          .where((word) => word.isNotEmpty)
          .toList();
    } on Exception {
      _words = 'practice every day and make progress with focus and patience'
          .split(' ');
    }
    _loaded = true;
  }

  String generatePassage({
    required TestMode mode,
    required TestDifficulty difficulty,
    String customText = '',
  }) {
    if (mode == TestMode.custom && customText.trim().isNotEmpty) {
      return customText.trim();
    }
    if (_words.isEmpty) return 'Type with focus and find your flow.';

    final maxLength = switch (difficulty) {
      TestDifficulty.easy => 5,
      TestDifficulty.medium => 8,
      TestDifficulty.hard => 11,
      TestDifficulty.expert => 20,
    };
    final count = mode == TestMode.paragraph ? 190 : 150;
    final candidates = _words
        .where((word) => word.length <= maxLength && word.length > 1)
        .toList();

    if (candidates.isEmpty) return 'Practice and improve your typing skills everyday.';

    final result = <String>[];
    String previous = '';

    for (var i = 0; i < count; i++) {
      var word = candidates[_random.nextInt(candidates.length)];
      if (word == previous && candidates.length > 1) {
        final start = candidates.indexOf(word);
        word = candidates[(start + 1 + _random.nextInt(candidates.length - 1)) %
            candidates.length];
      }
      if (mode == TestMode.sentences && (i == 0 || i % 9 == 0)) {
        word = '${word[0].toUpperCase()}${word.substring(1)}';
      }
      if ((mode == TestMode.sentences || mode == TestMode.paragraph) &&
          i % 9 == 8) {
        word = '$word.';
      } else if (mode == TestMode.punctuation && i % 7 == 6) {
        word = '$word,';
      }
      if (mode == TestMode.numbers && i % 8 == 7) {
        result.add('${_random.nextInt(900) + 100}');
      }
      result.add(word);
      previous = word.replaceAll(RegExp('[^a-zA-Z]'), '').toLowerCase();
    }

    if (mode == TestMode.paragraph) {
      for (var i = 17; i < result.length; i += 18) {
        result[i] = '${result[i].replaceAll(RegExp(r'[.,!?]$'), '')}.\n';
      }
    }
    return '${result.join(' ')} ';
  }
}

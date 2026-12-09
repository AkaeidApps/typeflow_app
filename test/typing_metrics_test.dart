import 'package:flutter_test/flutter_test.dart';
import 'package:typeflow_app/features/typing_test/domain/typing_metrics.dart';

void main() {
  group('TypingMetrics', () {
    test('calculates net and gross WPM, CPM, and accuracy', () {
      final metrics = TypingMetrics.fromText(
        target: 'hello world',
        typed: 'hello worle',
        elapsed: const Duration(minutes: 1),
      );

      expect(metrics.correctCharacters, 10);
      expect(metrics.incorrectCharacters, 1);
      expect(metrics.extraCharacters, 0);
      expect(metrics.wpm, 2);
      expect(metrics.grossWpm, 2.2);
      expect(metrics.cpm, 11);
      expect(metrics.accuracy, closeTo(90.909, .001));
    });

    test('counts extra characters as errors', () {
      final metrics = TypingMetrics.fromText(
        target: 'cat',
        typed: 'cats',
        elapsed: const Duration(seconds: 30),
      );

      expect(metrics.correctCharacters, 3);
      expect(metrics.extraCharacters, 1);
      expect(metrics.errors, 1);
      expect(metrics.accuracy, 75);
    });

    test('returns safe zero-speed metrics for empty elapsed time', () {
      final metrics = TypingMetrics.fromText(
        target: 'word',
        typed: '',
        elapsed: Duration.zero,
      );

      expect(metrics.wpm, 0);
      expect(metrics.grossWpm, 0);
      expect(metrics.cpm, 0);
      expect(metrics.accuracy, 100);
      expect(metrics.errors, 0);
    });
  });
}

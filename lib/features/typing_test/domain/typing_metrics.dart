class TypingMetrics {
  const TypingMetrics({
    required this.elapsed,
    required this.correctCharacters,
    required this.incorrectCharacters,
    required this.extraCharacters,
    required this.typedCharacters,
  });

  final Duration elapsed;
  final int correctCharacters;
  final int incorrectCharacters;
  final int extraCharacters;
  final int typedCharacters;

  double get minutes => elapsed.inMicroseconds <= 0
      ? 0
      : elapsed.inMicroseconds / Duration.microsecondsPerMinute;

  double get wpm => minutes == 0 ? 0 : correctCharacters / 5 / minutes;

  double get grossWpm => minutes == 0 ? 0 : typedCharacters / 5 / minutes;

  double get cpm => minutes == 0 ? 0 : typedCharacters / minutes;

  double get accuracy =>
      typedCharacters == 0 ? 100 : correctCharacters * 100 / typedCharacters;

  int get errors => incorrectCharacters + extraCharacters;

  factory TypingMetrics.fromText({
    required String target,
    required String typed,
    required Duration elapsed,
  }) {
    var correct = 0;
    var incorrect = 0;
    final compared = typed.length < target.length
        ? typed.length
        : target.length;
    for (var i = 0; i < compared; i++) {
      if (typed[i] == target[i]) {
        correct++;
      } else {
        incorrect++;
      }
    }
    final extra = typed.length > target.length
        ? typed.length - target.length
        : 0;
    return TypingMetrics(
      elapsed: elapsed,
      correctCharacters: correct,
      incorrectCharacters: incorrect,
      extraCharacters: extra,
      typedCharacters: typed.length,
    );
  }
}

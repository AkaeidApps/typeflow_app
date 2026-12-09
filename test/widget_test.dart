import 'package:flutter_test/flutter_test.dart';
import 'package:typeflow_app/main.dart';

void main() {
  testWidgets('TypeFlow shows the native typing test', (tester) async {
    await tester.pumpWidget(const TypeflowApp());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('TypeFlow'), findsOneWidget);
    expect(find.text('Master Your Typing Speed.'), findsOneWidget);
    expect(find.text('30 s'), findsOneWidget);
    expect(
      find.text(
        'Click the passage and type to begin. Backspace works as usual.',
      ),
      findsOneWidget,
    );
  });
}

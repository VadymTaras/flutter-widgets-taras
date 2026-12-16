import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_widgets_taras/widgets/animated_counter.dart';
import 'package:material_ui/material_ui.dart';

Widget wrap(Widget child) => MaterialApp(home: Scaffold(body: Center(child: child)));
String value(WidgetTester t) => t.widget<Text>(find.byKey(const ValueKey('counter-value'))).data!;

void main() {
  testWidgets('починається з initialValue', (tester) async {
    await tester.pumpWidget(wrap(const AnimatedCounter(initialValue: 4, maxValue: 10)));
    expect(value(tester), '4');
    expect(find.text('4 з 10'), findsOneWidget);
  });

  testWidgets('кнопки змінюють значення', (tester) async {
    await tester.pumpWidget(wrap(const AnimatedCounter(initialValue: 1, maxValue: 5)));
    await tester.tap(find.byKey(const ValueKey('inc')));
    await tester.pumpAndSettle();
    expect(value(tester), '2');
    await tester.tap(find.byKey(const ValueKey('dec')));
    await tester.pumpAndSettle();
    expect(value(tester), '1');
  });

  testWidgets('не виходить за 0 і за максимум; на максимумі змінюється підпис', (tester) async {
    await tester.pumpWidget(wrap(const AnimatedCounter(initialValue: 0, maxValue: 2)));
    expect(tester.widget<FilledButton>(find.descendant(of: find.byKey(const ValueKey('dec')), matching: find.byType(FilledButton))).onPressed, isNull);
    for (var i = 0; i < 3; i++) {
      await tester.tap(find.byKey(const ValueKey('inc')));
      await tester.pumpAndSettle();
    }
    expect(value(tester), '2');
    expect(find.text('Максимум досягнуто'), findsOneWidget);
  });

  testWidgets('initialValue більший за максимум обрізається', (tester) async {
    await tester.pumpWidget(wrap(const AnimatedCounter(initialValue: 50, maxValue: 10)));
    expect(value(tester), '10');
  });

  testWidgets('прогрес-бар відображає частку значення', (tester) async {
    await tester.pumpWidget(wrap(const AnimatedCounter(initialValue: 5, maxValue: 10)));
    await tester.pumpAndSettle();
    expect(tester.widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator)).value, closeTo(0.5, 0.001));
  });
}

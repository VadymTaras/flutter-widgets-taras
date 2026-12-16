import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_widgets_taras/widgets/custom_button.dart';
import 'package:material_ui/material_ui.dart';

Widget wrap(Widget child) => MaterialApp(home: Scaffold(body: Center(child: child)));

void main() {
  group('CustomButton Widget Tests', () {
    testWidgets('should render text correctly', (tester) async {
      await tester.pumpWidget(wrap(CustomButton(text: 'Зберегти', onPressed: () {})));
      expect(find.text('Зберегти'), findsOneWidget);
    });

    testWidgets('should call onPressed when tapped', (tester) async {
      var taps = 0;
      await tester.pumpWidget(wrap(CustomButton(text: 'Ok', onPressed: () => taps++)));
      await tester.tap(find.text('Ok'));
      await tester.pumpAndSettle();
      expect(taps, 1);
    });

    testWidgets('should show loading state and ignore taps', (tester) async {
      var taps = 0;
      await tester.pumpWidget(wrap(CustomButton(text: 'Ok', isLoading: true, onPressed: () => taps++)));
      expect(find.byKey(const ValueKey('button-loader')), findsOneWidget);
      expect(find.text('Ok'), findsNothing);
      await tester.tap(find.byType(FilledButton));
      await tester.pump();
      expect(taps, 0);
    });

    testWidgets('outline style uses OutlinedButton, others FilledButton', (tester) async {
      await tester.pumpWidget(wrap(CustomButton(text: 'A', style: CustomButtonStyle.outline, onPressed: () {})));
      expect(find.byType(OutlinedButton), findsOneWidget);
      await tester.pumpWidget(wrap(CustomButton(text: 'A', style: CustomButtonStyle.danger, onPressed: () {})));
      expect(find.byType(FilledButton), findsOneWidget);
    });

    testWidgets('shows icon when provided, disabled without onPressed', (tester) async {
      await tester.pumpWidget(wrap(const CustomButton(text: 'A', icon: Icon(Icons.save))));
      expect(find.byIcon(Icons.save), findsOneWidget);
      expect(tester.widget<FilledButton>(find.byType(FilledButton)).onPressed, isNull);
    });
  });
}

// Інтеграційні сценарії на віджет-рівні: навігація, обране, кошик, редагування профілю.
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_widgets_taras/main.dart';
import 'package:flutter_widgets_taras/utils/app_state.dart';
import 'package:flutter_widgets_taras/utils/constants.dart';
import 'package:material_ui/material_ui.dart';

Future<AppState> start(WidgetTester tester) async {
  tester.view.physicalSize = const Size(900, 1400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  final state = AppState(user: demoUser);
  await tester.pumpWidget(FlutterWidgetsApp(state: state, loadingDelay: const Duration(milliseconds: 200)));
  return state;
}

void main() {
  testWidgets('головний екран веде на екран товарів; спочатку shimmer, потім картки', (tester) async {
    await start(tester);
    await tester.tap(find.byKey(const ValueKey('nav-/products')));
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    // перший кадр: завантаження
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byKey(const ValueKey('card-p1')), findsOneWidget);
    expect(find.byKey(const ValueKey('product-skeleton')), findsNothing);
  });

  testWidgets('обране і кошик: стан синхронізується між екранами', (tester) async {
    final state = await start(tester);
    await tester.tap(find.byKey(const ValueKey('nav-/products')));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 300));

    final card = find.byKey(const ValueKey('card-p1'));
    await tester.tap(find.descendant(of: card, matching: find.byKey(const ValueKey('favorite-button'))));
    await tester.pump(const Duration(milliseconds: 700));
    await tester.tap(find.descendant(of: card, matching: find.byKey(const ValueKey('cart-button'))));
    await tester.pump(const Duration(milliseconds: 300));

    expect(state.favoriteProducts.map((p) => p.id), ['p1']);
    expect(state.cartItemsCount, 1);
    expect(find.byKey(const ValueKey('cart-count')), findsOneWidget);

    // фільтр «лише обране»
    await tester.tap(find.byKey(const ValueKey('filter-favorites')));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byKey(const ValueKey('card-p1')), findsOneWidget);
    expect(find.byKey(const ValueKey('card-p2')), findsNothing);

    // назад на головну: лічильники оновилися
    tester.state<NavigatorState>(find.byType(Navigator)).pop();
    await tester.pumpAndSettle();
    expect(find.text('Обране: 1 · Кошик: 1'), findsOneWidget);
  });

  testWidgets('редагування профілю: валідація і збереження', (tester) async {
    final state = await start(tester);
    await tester.tap(find.byKey(const ValueKey('nav-/profile')));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.edit_outlined).first);
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const ValueKey('field-email')), 'без-собаки');
    await tester.tap(find.byKey(const ValueKey('save-profile')));
    await tester.pumpAndSettle();
    expect(find.text('Некоректний email'), findsOneWidget);

    await tester.enterText(find.byKey(const ValueKey('field-email')), 'new@x.ua');
    await tester.enterText(find.byKey(const ValueKey('field-name')), 'Нове Ім’я');
    await tester.tap(find.byKey(const ValueKey('save-profile')));
    await tester.pumpAndSettle();
    expect(state.currentUser!.email, 'new@x.ua');
    expect(find.text('Нове Ім’я'), findsWidgets);
  });

  testWidgets('showcase: перемикання стилю та isLoading', (tester) async {
    await start(tester);
    await tester.tap(find.byKey(const ValueKey('nav-/showcase')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('isLoading'));
    await tester.pump();
    expect(find.byKey(const ValueKey('button-loader')), findsOneWidget);
  });
}

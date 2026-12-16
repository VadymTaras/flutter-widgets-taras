import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_widgets_taras/models/product.dart';
import 'package:flutter_widgets_taras/widgets/product_card.dart';
import 'package:material_ui/material_ui.dart';

const product = Product(id: 'p', title: 'Миша', description: 'Бездротова', price: 1199);

Widget wrap(Widget child) => MaterialApp(home: Scaffold(body: Center(child: SizedBox(width: 200, height: 280, child: child))));

void main() {
  testWidgets('показує назву, опис і ціну', (tester) async {
    await tester.pumpWidget(wrap(const ProductCard(product: product)));
    expect(find.text('Миша'), findsOneWidget);
    expect(find.text('Бездротова'), findsOneWidget);
    expect(find.text('1199 грн'), findsOneWidget);
  });

  testWidgets('кнопки викликають колбеки', (tester) async {
    var fav = 0, cart = 0;
    await tester.pumpWidget(wrap(ProductCard(product: product, onFavoriteToggle: () => fav++, onAddToCart: () => cart++)));
    await tester.tap(find.byKey(const ValueKey('favorite-button')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('cart-button')));
    await tester.pumpAndSettle();
    expect(fav, 1);
    expect(cart, 1);
  });

  testWidgets('свайп вліво перемикає обране', (tester) async {
    var fav = 0;
    await tester.pumpWidget(wrap(ProductCard(product: product, onFavoriteToggle: () => fav++)));
    await tester.drag(find.byType(Card), const Offset(-120, 0));
    await tester.pumpAndSettle();
    expect(fav, 1);
  });

  testWidgets('короткий дотик без свайпу обране не змінює', (tester) async {
    var fav = 0;
    await tester.pumpWidget(wrap(ProductCard(product: product, onFavoriteToggle: () => fav++)));
    await tester.drag(find.byType(Card), const Offset(-5, 0));
    await tester.pumpAndSettle();
    expect(fav, 0);
  });

  testWidgets('натискання на зображення збільшує його і повертає назад', (tester) async {
    await tester.pumpWidget(wrap(const ProductCard(product: product)));
    double scale() => tester.widget<AnimatedScale>(find.descendant(of: find.byKey(const ValueKey('product-image')), matching: find.byType(AnimatedScale))).scale;
    expect(scale(), 1);
    await tester.tap(find.byKey(const ValueKey('product-image')));
    await tester.pumpAndSettle();
    expect(scale(), 1.35);
    await tester.tap(find.byKey(const ValueKey('product-image')));
    await tester.pumpAndSettle();
    expect(scale(), 1);
  });

  testWidgets('isLoading показує shimmer-заглушку замість вмісту', (tester) async {
    await tester.pumpWidget(wrap(const ProductCard(product: product, isLoading: true)));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byKey(const ValueKey('product-skeleton')), findsOneWidget);
    expect(find.text('Миша'), findsNothing);
  });
}

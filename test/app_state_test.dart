import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_widgets_taras/models/product.dart';
import 'package:flutter_widgets_taras/models/user.dart';
import 'package:flutter_widgets_taras/utils/app_state.dart';

const a = Product(id: 'a', title: 'A', description: '', price: 10);
const b = Product(id: 'b', title: 'B', description: '', price: 20);

void main() {
  group('AppState', () {
    late AppState s;
    late int notified;
    setUp(() {
      s = AppState(user: const User(name: 'Іван', email: 'i@x.ua'));
      notified = 0;
      s.addListener(() => notified++);
    });

    test('toggleFavorite додає і прибирає, повідомляє слухачів', () {
      s.toggleFavorite(a);
      expect(s.isFavorite(a), isTrue);
      s.toggleFavorite(a);
      expect(s.isFavorite(a), isFalse);
      expect(notified, 2);
    });

    test('список обраного для читання', () {
      s.toggleFavorite(a);
      expect(() => s.favoriteProducts.add(b), throwsUnsupportedError);
    });

    test('addToCart рахує кількість і суму', () {
      s.addToCart(a);
      s.addToCart(a);
      s.addToCart(b);
      expect(s.quantityOf(a), 2);
      expect(s.cartItemsCount, 3);
    });

    test('ліміт одного товару', () {
      for (var i = 0; i < AppState.maxPerItem; i++) {
        s.addToCart(a);
      }
      expect(() => s.addToCart(a), throwsStateError);
      expect(s.quantityOf(a), AppState.maxPerItem);
    });

    test('clearCart очищає, а повторний виклик нічого не сповіщає', () {
      s.addToCart(a);
      s.clearCart();
      final after = notified;
      s.clearCart();
      expect(s.cartItemsCount, 0);
      expect(notified, after);
    });

    test('updateUser перевіряє дані', () {
      expect(() => s.updateUser(const User(name: ' ', email: 'a@b')), throwsArgumentError);
      expect(() => s.updateUser(const User(name: 'А', email: 'без-собаки')), throwsArgumentError);
      s.updateUser(const User(name: 'Нове', email: 'n@x.ua'));
      expect(s.currentUser!.name, 'Нове');
    });
  });
}

import 'package:material_ui/material_ui.dart';

import '../models/product.dart';
import '../models/user.dart';

/// Єдине джерело правди про обране, кошик і користувача.
/// Списки зовні лише для читання; кожна зміна створює нову колекцію.
class AppState extends ChangeNotifier {
  List<Product> _favorites = const [];
  Map<String, int> _cart = const {};
  User? _currentUser;

  AppState({User? user}) : _currentUser = user;

  List<Product> get favoriteProducts => List.unmodifiable(_favorites);
  User? get currentUser => _currentUser;
  int get cartItemsCount => _cart.values.fold(0, (a, b) => a + b);
  int quantityOf(Product p) => _cart[p.id] ?? 0;
  bool isFavorite(Product p) => _favorites.contains(p);

  void toggleFavorite(Product product) {
    _favorites = isFavorite(product)
        ? _favorites.where((p) => p != product).toList()
        : [..._favorites, product];
    notifyListeners();
  }

  void addToCart(Product product) {
    if (quantityOf(product) >= maxPerItem) {
      throw StateError('Не більше $maxPerItem шт. одного товару');
    }
    _cart = {..._cart, product.id: quantityOf(product) + 1};
    notifyListeners();
  }

  void clearCart() {
    if (_cart.isEmpty) return;
    _cart = const {};
    notifyListeners();
  }

  void updateUser(User user) {
    if (user.name.trim().isEmpty) throw ArgumentError('Ім’я не може бути порожнім');
    if (!user.email.contains('@')) throw ArgumentError('Некоректний email');
    _currentUser = user;
    notifyListeners();
  }

  static const int maxPerItem = 9;
}

/// Дає доступ до [AppState] будь-якому віджету нижче в дереві.
class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child}) : super(notifier: state);

  static AppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope не знайдено вище в дереві');
    return scope!.notifier!;
  }
}

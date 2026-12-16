import 'package:material_ui/material_ui.dart';

import '../utils/app_state.dart';
import '../utils/constants.dart';
import '../widgets/product_card.dart';

class ProductsScreen extends StatefulWidget {
  /// Скільки показувати shimmer перед появою товарів (імітація завантаження).
  final Duration loadingDelay;
  const ProductsScreen({super.key, this.loadingDelay = const Duration(milliseconds: 1200)});

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  bool _loading = true;
  bool _onlyFavorites = false;

  @override
  void initState() {
    super.initState();
    Future.delayed(widget.loadingDelay, () {
      if (mounted) setState(() => _loading = false);
    });
  }

  void _addToCart(BuildContext context, AppState state, String title, dynamic product) {
    try {
      state.addToCart(product);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text('«$title» додано в кошик')));
    } on StateError catch (e) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final items = _onlyFavorites ? state.favoriteProducts : demoProducts;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Товари'),
        actions: [
          IconButton(
            key: const ValueKey('filter-favorites'),
            tooltip: 'Лише обране',
            isSelected: _onlyFavorites,
            icon: const Icon(Icons.favorite_border),
            selectedIcon: const Icon(Icons.favorite),
            onPressed: () => setState(() => _onlyFavorites = !_onlyFavorites),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Center(
              child: Badge(
                label: Text('${state.cartItemsCount}', key: const ValueKey('cart-count')),
                isLabelVisible: state.cartItemsCount > 0,
                child: const Icon(Icons.shopping_cart_outlined),
              ),
            ),
          ),
        ],
      ),
      body: items.isEmpty && !_loading
          ? const Center(child: Text('Поки нічого немає. Свайпніть картку, щоб додати в обране.'))
          : GridView.builder(
              padding: const EdgeInsets.all(kPadding),
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 240,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 0.72,
              ),
              itemCount: _loading ? demoProducts.length : items.length,
              itemBuilder: (context, i) {
                if (_loading) return const ProductCardSkeleton();
                final p = items[i];
                return ProductCard(
                  key: ValueKey('card-${p.id}'),
                  product: p,
                  isFavorite: state.isFavorite(p),
                  onFavoriteToggle: () => state.toggleFavorite(p),
                  onAddToCart: () => _addToCart(context, state, p.title, p),
                );
              },
            ),
    );
  }
}

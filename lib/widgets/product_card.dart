import 'package:material_ui/material_ui.dart';

import '../models/product.dart';
import '../utils/constants.dart';
import '../utils/themes.dart';

/// Картка товару.
/// - свайп вліво/вправо додає або прибирає з обраного (з "сердечком", що спливає);
/// - натискання на зображення збільшує його (zoom);
/// - кнопки мають анімацію натискання;
/// - [isLoading] показує shimmer-заглушку.
class ProductCard extends StatefulWidget {
  final Product product;
  final bool isFavorite;
  final bool isLoading;
  final VoidCallback? onFavoriteToggle;
  final VoidCallback? onAddToCart;

  const ProductCard({
    super.key,
    required this.product,
    this.isFavorite = false,
    this.isLoading = false,
    this.onFavoriteToggle,
    this.onAddToCart,
  });

  @override
  State<ProductCard> createState() => _ProductCardState();
}

class _ProductCardState extends State<ProductCard> with SingleTickerProviderStateMixin {
  bool _zoomed = false;
  late final AnimationController _heart;
  double _drag = 0;

  @override
  void initState() {
    super.initState();
    _heart = AnimationController(vsync: this, duration: const Duration(milliseconds: 600));
  }

  @override
  void dispose() {
    _heart.dispose();
    super.dispose();
  }

  void _toggleFavorite() {
    widget.onFavoriteToggle?.call();
    _heart.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    if (widget.isLoading) return const ProductCardSkeleton();
    final scheme = Theme.of(context).colorScheme;
    final p = widget.product;

    return GestureDetector(
      onHorizontalDragUpdate: (d) => setState(() => _drag = (_drag + d.delta.dx).clamp(-40.0, 40.0)),
      onHorizontalDragEnd: (d) {
        final swiped = _drag.abs() > 30 || d.velocity.pixelsPerSecond.dx.abs() > 400;
        setState(() => _drag = 0);
        if (swiped) _toggleFavorite();
      },
      onHorizontalDragCancel: () => setState(() => _drag = 0),
      child: AnimatedContainer(
        duration: kFast,
        transform: Matrix4.translationValues(_drag, 0, 0),
        child: Card(
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: GestureDetector(
                  key: const ValueKey('product-image'),
                  onTap: () => setState(() => _zoomed = !_zoomed),
                  child: ClipRect(
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        AnimatedScale(
                          scale: _zoomed ? 1.35 : 1,
                          duration: const Duration(milliseconds: 250),
                          curve: Curves.easeOutCubic,
                          child: Container(
                            color: seedColor(p.colorSeed, scheme),
                            child: Icon(Icons.devices_other, size: 48, color: Colors.white.withValues(alpha: 0.9)),
                          ),
                        ),
                        Center(
                          child: FadeTransition(
                            opacity: Tween(begin: 1.0, end: 0.0).animate(CurvedAnimation(parent: _heart, curve: const Interval(0.4, 1))),
                            child: ScaleTransition(
                              scale: Tween(begin: 0.4, end: 1.6).animate(CurvedAnimation(parent: _heart, curve: Curves.easeOut)),
                              child: Icon(
                                widget.isFavorite ? Icons.favorite : Icons.heart_broken,
                                color: Colors.white,
                                size: 56,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 4, 4),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(p.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.titleSmall),
                          Text(p.description, maxLines: 1, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.bodySmall),
                          const SizedBox(height: 4),
                          Text(p.priceLabel, style: Theme.of(context).textTheme.titleMedium?.copyWith(color: scheme.primary)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  _TapScale(
                    child: IconButton(
                      key: const ValueKey('favorite-button'),
                      tooltip: widget.isFavorite ? 'Прибрати з обраного' : 'В обране',
                      onPressed: _toggleFavorite,
                      icon: AnimatedSwitcher(
                        duration: kFast,
                        child: Icon(
                          widget.isFavorite ? Icons.favorite : Icons.favorite_border,
                          key: ValueKey(widget.isFavorite),
                          color: widget.isFavorite ? Colors.redAccent : null,
                        ),
                      ),
                    ),
                  ),
                  _TapScale(
                    child: IconButton(
                      key: const ValueKey('cart-button'),
                      tooltip: 'У кошик',
                      onPressed: widget.onAddToCart,
                      icon: const Icon(Icons.add_shopping_cart),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Коротке стискання дочірнього віджета під час натискання.
class _TapScale extends StatefulWidget {
  final Widget child;
  const _TapScale({required this.child});

  @override
  State<_TapScale> createState() => _TapScaleState();
}

class _TapScaleState extends State<_TapScale> {
  double _s = 1;

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: (_) => setState(() => _s = 0.85),
      onPointerUp: (_) => setState(() => _s = 1),
      onPointerCancel: (_) => setState(() => _s = 1),
      child: AnimatedScale(scale: _s, duration: const Duration(milliseconds: 100), child: widget.child),
    );
  }
}

/// Заглушка картки з ефектом shimmer (смуга світла, що біжить).
class ProductCardSkeleton extends StatefulWidget {
  const ProductCardSkeleton({super.key});

  @override
  State<ProductCardSkeleton> createState() => _ProductCardSkeletonState();
}

class _ProductCardSkeletonState extends State<ProductCardSkeleton> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200))..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final base = Theme.of(context).colorScheme.surfaceContainerHighest;
    Widget bar(double w, double h) => Container(width: w, height: h, decoration: BoxDecoration(color: base, borderRadius: BorderRadius.circular(6)));
    return Card(
      key: const ValueKey('product-skeleton'),
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, child) => ShaderMask(
          blendMode: BlendMode.srcATop,
          shaderCallback: (rect) => LinearGradient(
            begin: Alignment(-1.5 + 3 * _c.value, 0),
            end: Alignment(-0.5 + 3 * _c.value, 0),
            colors: [base, Colors.white.withValues(alpha: 0.7), base],
            stops: const [0.2, 0.5, 0.8],
          ).createShader(rect),
          child: child,
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: Container(decoration: BoxDecoration(color: base, borderRadius: BorderRadius.circular(10)))),
              const SizedBox(height: 10),
              bar(110, 14),
              const SizedBox(height: 6),
              bar(80, 10),
              const SizedBox(height: 8),
              bar(50, 14),
            ],
          ),
        ),
      ),
    );
  }
}

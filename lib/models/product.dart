class Product {
  final String id;
  final String title;
  final String description;
  final double price;
  final int colorSeed;

  const Product({
    required this.id,
    required this.title,
    required this.description,
    required this.price,
    this.colorSeed = 0,
  });

  String get priceLabel => '${price.toStringAsFixed(0)} грн';

  @override
  bool operator ==(Object other) => other is Product && other.id == id;

  @override
  int get hashCode => id.hashCode;
}

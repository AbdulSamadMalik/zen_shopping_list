class ShoppingItem {
  final String id;
  final String name;
  final double quantity;
  final String unit;
  final double? price;
  final bool isInCart;

  const ShoppingItem({
    required this.id,
    required this.name,
    this.quantity = 1.0,
    this.unit = 'pcs',
    this.price,
    this.isInCart = false,
  });

  ShoppingItem copyWith({
    String? id,
    String? name,
    double? quantity,
    String? unit,
    double? price,
    bool? isInCart,
  }) {
    return ShoppingItem(
      id: id ?? this.id,
      name: name ?? this.name,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
      price: price ?? this.price,
      isInCart: isInCart ?? this.isInCart,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'quantity': quantity,
      'unit': unit,
      'price': price,
      'isInCart': isInCart,
    };
  }

  factory ShoppingItem.fromJson(Map<String, dynamic> json) {
    return ShoppingItem(
      id: json['id'] as String,
      name: json['name'] as String,
      quantity: (json['quantity'] as num?)?.toDouble() ?? 1.0,
      unit: json['unit'] as String? ?? 'pcs',
      price: (json['price'] as num?)?.toDouble(),
      isInCart: json['isInCart'] as bool? ?? false,
    );
  }
}

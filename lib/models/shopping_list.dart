import 'shopping_item.dart';

class ShoppingList {
  final String id;
  final String name;
  final DateTime createdAt;
  final List<ShoppingItem> items;

  const ShoppingList({
    required this.id,
    required this.name,
    required this.createdAt,
    this.items = const [],
  });

  ShoppingList copyWith({
    String? id,
    String? name,
    DateTime? createdAt,
    List<ShoppingItem>? items,
  }) {
    return ShoppingList(
      id: id ?? this.id,
      name: name ?? this.name,
      createdAt: createdAt ?? this.createdAt,
      items: items ?? this.items,
    );
  }

  double get totalPrice {
    return items.fold(0.0, (sum, item) {
      final itemPrice = item.price ?? 0.0;
      return sum + (itemPrice * item.quantity);
    });
  }

  double get cartTotal {
    return items.where((item) => item.isInCart).fold(0.0, (sum, item) {
      final itemPrice = item.price ?? 0.0;
      return sum + (itemPrice * item.quantity);
    });
  }

  int get itemCount => items.length;
  int get cartItemCount => items.where((item) => item.isInCart).length;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'createdAt': createdAt.toIso8601String(),
      'items': items.map((item) => item.toJson()).toList(),
    };
  }

  factory ShoppingList.fromJson(Map<String, dynamic> json) {
    return ShoppingList(
      id: json['id'] as String,
      name: json['name'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      items:
          (json['items'] as List<dynamic>?)
              ?.map(
                (item) => ShoppingItem.fromJson(item as Map<String, dynamic>),
              )
              .toList() ??
          [],
    );
  }
}

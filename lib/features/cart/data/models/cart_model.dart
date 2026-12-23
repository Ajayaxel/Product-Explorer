import '../../domain/entities/cart.dart';

/// Data transfer model for DummyJSON cart line items.
class CartItemModel extends CartItem {
  const CartItemModel({
    required super.id,
    required super.title,
    required super.price,
    required super.quantity,
    required super.total,
    required super.discountPercentage,
    required super.discountedTotal,
    required super.thumbnail,
  });

  factory CartItemModel.fromJson(Map<String, dynamic> json) {
    return CartItemModel(
      id: (json['id'] as num).toInt(),
      title: (json['title'] as String?) ?? '',
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      quantity: (json['quantity'] as num?)?.toInt() ?? 1,
      total: (json['total'] as num?)?.toDouble() ?? 0.0,
      discountPercentage:
          (json['discountPercentage'] as num?)?.toDouble() ?? 0.0,
      discountedTotal: (json['discountedTotal'] as num?)?.toDouble() ?? 0.0,
      thumbnail: (json['thumbnail'] as String?) ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'price': price,
      'quantity': quantity,
      'total': total,
      'discountPercentage': discountPercentage,
      'discountedTotal': discountedTotal,
      'thumbnail': thumbnail,
    };
  }
}

/// Data transfer model for DummyJSON `/carts` and `/carts/{id}` payloads.
class CartModel extends Cart {
  const CartModel({
    required super.id,
    required super.userId,
    required super.products,
    required super.total,
    required super.discountedTotal,
    required super.totalProducts,
    required super.totalQuantity,
  });

  factory CartModel.fromJson(Map<String, dynamic> json) {
    final rawProducts = json['products'] as List<dynamic>? ?? const [];
    final items = rawProducts
        .whereType<Map<String, dynamic>>()
        .map(CartItemModel.fromJson)
        .toList(growable: false);

    return CartModel(
      id: (json['id'] as num).toInt(),
      userId: (json['userId'] as num?)?.toInt() ?? 0,
      products: items,
      total: (json['total'] as num?)?.toDouble() ?? 0.0,
      discountedTotal: (json['discountedTotal'] as num?)?.toDouble() ?? 0.0,
      totalProducts: (json['totalProducts'] as num?)?.toInt() ?? items.length,
      totalQuantity: (json['totalQuantity'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'total': total,
      'discountedTotal': discountedTotal,
      'totalProducts': totalProducts,
      'totalQuantity': totalQuantity,
      'products': products
          .map(
            (p) => CartItemModel(
              id: p.id,
              title: p.title,
              price: p.price,
              quantity: p.quantity,
              total: p.total,
              discountPercentage: p.discountPercentage,
              discountedTotal: p.discountedTotal,
              thumbnail: p.thumbnail,
            ).toJson(),
          )
          .toList(growable: false),
    };
  }
}

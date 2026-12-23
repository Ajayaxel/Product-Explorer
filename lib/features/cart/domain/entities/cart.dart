import 'package:equatable/equatable.dart';

/// Line item inside a DummyJSON or local shopping cart.
class CartItem extends Equatable {
  const CartItem({
    required this.id,
    required this.title,
    required this.price,
    required this.quantity,
    required this.total,
    required this.discountPercentage,
    required this.discountedTotal,
    required this.thumbnail,
  });

  final int id;
  final String title;
  final double price;
  final int quantity;
  final double total;
  final double discountPercentage;
  final double discountedTotal;
  final String thumbnail;

  String get formattedPrice => '\$${price.toStringAsFixed(2)}';
  String get formattedTotal => '\$${total.toStringAsFixed(2)}';
  String get formattedDiscountedTotal =>
      '\$${discountedTotal.toStringAsFixed(2)}';

  CartItem copyWith({int? quantity}) {
    final nextQty = quantity ?? this.quantity;
    final nextTotal = price * nextQty;
    final factor = 1 - (discountPercentage / 100);
    final nextDiscounted = nextTotal * (factor > 0 ? factor : 1);
    return CartItem(
      id: id,
      title: title,
      price: price,
      quantity: nextQty,
      total: nextTotal,
      discountPercentage: discountPercentage,
      discountedTotal: nextDiscounted,
      thumbnail: thumbnail,
    );
  }

  @override
  List<Object?> get props => [
        id,
        title,
        price,
        quantity,
        total,
        discountPercentage,
        discountedTotal,
        thumbnail,
      ];
}

/// Domain entity representing a cart returned by `/carts` or `/carts/{id}`.
class Cart extends Equatable {
  const Cart({
    required this.id,
    required this.userId,
    required this.products,
    required this.total,
    required this.discountedTotal,
    required this.totalProducts,
    required this.totalQuantity,
  });

  final int id;
  final int userId;
  final List<CartItem> products;
  final double total;
  final double discountedTotal;
  final int totalProducts;
  final int totalQuantity;

  String get formattedTotal => '\$${total.toStringAsFixed(2)}';
  String get formattedDiscountedTotal =>
      '\$${discountedTotal.toStringAsFixed(2)}';
  double get savings => (total - discountedTotal).clamp(0, double.infinity);
  String get formattedSavings => '\$${savings.toStringAsFixed(2)}';

  @override
  List<Object?> get props => [
        id,
        userId,
        products,
        total,
        discountedTotal,
        totalProducts,
        totalQuantity,
      ];
}

import 'package:equatable/equatable.dart';

/// Physical package dimensions returned by the DummyJSON product endpoint.
class ProductDimensions extends Equatable {
  const ProductDimensions({
    required this.width,
    required this.height,
    required this.depth,
  });

  final double width;
  final double height;
  final double depth;

  String get formatted =>
      '${width.toStringAsFixed(1)} × ${height.toStringAsFixed(1)} × ${depth.toStringAsFixed(1)} cm';

  @override
  List<Object?> get props => [width, height, depth];
}

/// Customer review attached to a [Product] from DummyJSON.
class ProductReview extends Equatable {
  const ProductReview({
    required this.rating,
    required this.comment,
    required this.reviewerName,
    required this.date,
  });

  final int rating;
  final String comment;
  final String reviewerName;
  final String date;

  @override
  List<Object?> get props => [rating, comment, reviewerName, date];
}

/// Domain entity representing a product fetched from the DummyJSON API.
class Product extends Equatable {
  const Product({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.price,
    required this.discountPercentage,
    required this.rating,
    required this.stock,
    required this.brand,
    required this.thumbnail,
    required this.images,
    this.sku = '',
    this.weight = 0,
    this.dimensions,
    this.barcode = '',
    this.updatedAt,
    this.warrantyInformation = '',
    this.shippingInformation = '',
    this.availabilityStatus = 'In Stock',
    this.returnPolicy = '',
    this.minimumOrderQuantity = 1,
    this.tags = const [],
    this.reviews = const [],
    this.isFavorite = false,
  });

  final int id;
  final String title;
  final String description;
  final String category;
  final double price;
  final double discountPercentage;
  final double rating;
  final int stock;
  final String brand;
  final String thumbnail;
  final List<String> images;
  final String sku;
  final double weight;
  final ProductDimensions? dimensions;
  final String barcode;
  final DateTime? updatedAt;
  final String warrantyInformation;
  final String shippingInformation;
  final String availabilityStatus;
  final String returnPolicy;
  final int minimumOrderQuantity;
  final List<String> tags;
  final List<ProductReview> reviews;
  final bool isFavorite;

  String get formattedPrice => '\$${price.toStringAsFixed(2)}';

  double get originalPrice {
    if (discountPercentage <= 0 || discountPercentage >= 100) return price;
    return price / (1 - (discountPercentage / 100));
  }

  String get formattedOriginalPrice => '\$${originalPrice.toStringAsFixed(2)}';

  String get formattedCategory => category
      .split('-')
      .map((w) => w.isEmpty ? w : '${w[0].toUpperCase()}${w.substring(1)}')
      .join(' ');

  List<String> get galleryImages {
    final seen = <String>{};
    final result = <String>[];
    for (final url in images) {
      if (url.isNotEmpty && seen.add(url)) {
        result.add(url);
      }
    }
    if (result.isEmpty && thumbnail.isNotEmpty) {
      result.add(thumbnail);
    }
    return result;
  }

  Product copyWith({bool? isFavorite}) {
    return Product(
      id: id,
      title: title,
      description: description,
      category: category,
      price: price,
      discountPercentage: discountPercentage,
      rating: rating,
      stock: stock,
      brand: brand,
      thumbnail: thumbnail,
      images: images,
      sku: sku,
      weight: weight,
      dimensions: dimensions,
      barcode: barcode,
      updatedAt: updatedAt,
      warrantyInformation: warrantyInformation,
      shippingInformation: shippingInformation,
      availabilityStatus: availabilityStatus,
      returnPolicy: returnPolicy,
      minimumOrderQuantity: minimumOrderQuantity,
      tags: tags,
      reviews: reviews,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }

  @override
  List<Object?> get props => [
        id,
        title,
        description,
        category,
        price,
        discountPercentage,
        rating,
        stock,
        brand,
        thumbnail,
        images,
        sku,
        weight,
        dimensions,
        barcode,
        updatedAt,
        warrantyInformation,
        shippingInformation,
        availabilityStatus,
        returnPolicy,
        minimumOrderQuantity,
        tags,
        reviews,
        isFavorite,
      ];
}

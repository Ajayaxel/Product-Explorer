import '../../domain/entities/product.dart';

/// Data transfer model for DummyJSON product dimensions.
class ProductDimensionsModel extends ProductDimensions {
  const ProductDimensionsModel({
    required super.width,
    required super.height,
    required super.depth,
  });

  factory ProductDimensionsModel.fromJson(Map<String, dynamic> json) {
    return ProductDimensionsModel(
      width: (json['width'] as num?)?.toDouble() ?? 0.0,
      height: (json['height'] as num?)?.toDouble() ?? 0.0,
      depth: (json['depth'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {'width': width, 'height': height, 'depth': depth};
  }
}

/// Data transfer model for DummyJSON review objects.
class ProductReviewModel extends ProductReview {
  const ProductReviewModel({
    required super.rating,
    required super.comment,
    required super.reviewerName,
    required super.date,
  });

  factory ProductReviewModel.fromJson(Map<String, dynamic> json) {
    return ProductReviewModel(
      rating: (json['rating'] as num?)?.toInt() ?? 0,
      comment: (json['comment'] as String?) ?? '',
      reviewerName: (json['reviewerName'] as String?) ?? 'Anonymous',
      date: (json['date'] as String?) ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'rating': rating,
      'comment': comment,
      'reviewerName': reviewerName,
      'date': date,
    };
  }
}

/// Data transfer model mapping DummyJSON product JSON to [Product].
class ProductModel extends Product {
  const ProductModel({
    required super.id,
    required super.title,
    required super.description,
    required super.category,
    required super.price,
    required super.discountPercentage,
    required super.rating,
    required super.stock,
    required super.brand,
    required super.thumbnail,
    required super.images,
    super.sku,
    super.weight,
    super.dimensions,
    super.barcode,
    super.updatedAt,
    super.warrantyInformation,
    super.shippingInformation,
    super.availabilityStatus,
    super.returnPolicy,
    super.minimumOrderQuantity,
    super.tags,
    super.reviews,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    final rawImages = json['images'] as List<dynamic>? ?? const [];
    final rawTags = json['tags'] as List<dynamic>? ?? const [];
    final rawReviews = json['reviews'] as List<dynamic>? ?? const [];
    final rawDimensions = json['dimensions'];
    final rawMeta = json['meta'];
    final rawUpdatedAt =
        rawMeta is Map<String, dynamic> ? rawMeta['updatedAt'] as String? : null;

    return ProductModel(
      id: (json['id'] as num).toInt(),
      title: (json['title'] as String?) ?? '',
      description: (json['description'] as String?) ?? '',
      category: (json['category'] as String?) ?? 'general',
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      discountPercentage:
          (json['discountPercentage'] as num?)?.toDouble() ?? 0.0,
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      stock: (json['stock'] as num?)?.toInt() ?? 0,
      brand: (json['brand'] as String?) ?? 'Unbranded',
      thumbnail: (json['thumbnail'] as String?) ?? '',
      images: rawImages.map((e) => e.toString()).toList(growable: false),
      sku: (json['sku'] as String?) ?? '',
      weight: (json['weight'] as num?)?.toDouble() ?? 0.0,
      dimensions: rawDimensions is Map<String, dynamic>
          ? ProductDimensionsModel.fromJson(rawDimensions)
          : null,
      barcode: rawMeta is Map<String, dynamic>
          ? (rawMeta['barcode'] as String?) ?? ''
          : '',
      updatedAt:
          rawUpdatedAt != null ? DateTime.tryParse(rawUpdatedAt)?.toUtc() : null,
      warrantyInformation: (json['warrantyInformation'] as String?) ?? '',
      shippingInformation: (json['shippingInformation'] as String?) ?? '',
      availabilityStatus:
          (json['availabilityStatus'] as String?) ?? 'In Stock',
      returnPolicy: (json['returnPolicy'] as String?) ?? '',
      minimumOrderQuantity:
          (json['minimumOrderQuantity'] as num?)?.toInt() ?? 1,
      tags: rawTags.map((e) => e.toString()).toList(growable: false),
      reviews: rawReviews
          .whereType<Map<String, dynamic>>()
          .map(ProductReviewModel.fromJson)
          .toList(growable: false),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'category': category,
      'price': price,
      'discountPercentage': discountPercentage,
      'rating': rating,
      'stock': stock,
      'brand': brand,
      'thumbnail': thumbnail,
      'images': images,
      'sku': sku,
      'weight': weight,
      if (dimensions != null)
        'dimensions': ProductDimensionsModel(
          width: dimensions!.width,
          height: dimensions!.height,
          depth: dimensions!.depth,
        ).toJson(),
      'meta': {
        'barcode': barcode,
        if (updatedAt != null) 'updatedAt': updatedAt!.toUtc().toIso8601String(),
      },
      'warrantyInformation': warrantyInformation,
      'shippingInformation': shippingInformation,
      'availabilityStatus': availabilityStatus,
      'returnPolicy': returnPolicy,
      'minimumOrderQuantity': minimumOrderQuantity,
      'tags': tags,
      'reviews': reviews
          .map(
            (r) => ProductReviewModel(
              rating: r.rating,
              comment: r.comment,
              reviewerName: r.reviewerName,
              date: r.date,
            ).toJson(),
          )
          .toList(growable: false),
    };
  }
}

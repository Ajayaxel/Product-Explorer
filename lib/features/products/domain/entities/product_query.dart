import 'package:equatable/equatable.dart';

/// Sort direction supported by DummyJSON (`asc` or `desc`).
enum ProductSortOrder { asc, desc }

/// Structured query parameters for DummyJSON product list, search, category,
/// pagination, field selection (`select`), sorting, and modified date range.
class ProductQuery extends Equatable {
  const ProductQuery({
    this.query = '',
    this.category = 'all',
    this.limit = 10,
    this.skip = 0,
    this.sortBy,
    this.order,
    this.modifiedAfter,
    this.modifiedBefore,
    this.select,
  });

  /// Optimized field projection for product listing cards while preserving
  /// offline-ready metadata.
  static const List<String> listingSelect = [
    'title',
    'price',
    'category',
    'rating',
    'discountPercentage',
    'brand',
    'thumbnail',
    'description',
    'images',
    'stock',
    'availabilityStatus',
    'meta',
  ];

  final String query;
  final String category;
  final int limit;
  final int skip;
  final String? sortBy;
  final ProductSortOrder? order;
  final DateTime? modifiedAfter;
  final DateTime? modifiedBefore;
  final List<String>? select;

  String get normalizedQuery => query.trim().toLowerCase();

  bool get hasActiveFilters =>
      (sortBy != null && sortBy!.isNotEmpty) ||
      modifiedAfter != null ||
      modifiedBefore != null;

  bool get isDefaultFeed =>
      normalizedQuery.isEmpty &&
      category == 'all' &&
      !hasActiveFilters;

  String get cacheKey => [
        category,
        normalizedQuery,
        sortBy ?? '',
        order?.name ?? '',
        modifiedAfter?.toUtc().toIso8601String() ?? '',
        modifiedBefore?.toUtc().toIso8601String() ?? '',
        select?.join(',') ?? '',
        limit,
        skip,
      ].join('|');

  Map<String, String> toQueryParameters() {
    final params = <String, String>{
      'limit': '$limit',
      'skip': '$skip',
    };
    if (query.trim().isNotEmpty) {
      params['q'] = query.trim();
    }
    if (sortBy != null && sortBy!.isNotEmpty) {
      params['sortBy'] = sortBy!;
      params['order'] = (order ?? ProductSortOrder.asc).name;
    }
    if (modifiedAfter != null) {
      params['modifiedAfter'] = modifiedAfter!.toUtc().toIso8601String();
    }
    if (modifiedBefore != null) {
      params['modifiedBefore'] = modifiedBefore!.toUtc().toIso8601String();
    }
    if (select != null && select!.isNotEmpty) {
      params['select'] = select!.join(',');
    }
    return params;
  }

  ProductQuery copyWith({
    String? query,
    String? category,
    int? limit,
    int? skip,
    String? sortBy,
    ProductSortOrder? order,
    DateTime? modifiedAfter,
    DateTime? modifiedBefore,
    List<String>? select,
  }) {
    return ProductQuery(
      query: query ?? this.query,
      category: category ?? this.category,
      limit: limit ?? this.limit,
      skip: skip ?? this.skip,
      sortBy: sortBy ?? this.sortBy,
      order: order ?? this.order,
      modifiedAfter: modifiedAfter ?? this.modifiedAfter,
      modifiedBefore: modifiedBefore ?? this.modifiedBefore,
      select: select ?? this.select,
    );
  }

  @override
  List<Object?> get props => [
        query,
        category,
        limit,
        skip,
        sortBy,
        order,
        modifiedAfter,
        modifiedBefore,
        select,
      ];
}

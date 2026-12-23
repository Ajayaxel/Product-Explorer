import 'package:equatable/equatable.dart';

import '../../domain/entities/product.dart';
import '../../domain/entities/product_query.dart';

enum ProductsStatus { initial, loading, loaded, empty, failure }

/// Immutable state emitted by [ProductsBloc].
final class ProductsState extends Equatable {
  const ProductsState({
    this.status = ProductsStatus.initial,
    this.products = const [],
    this.categories = const ['all'],
    this.selectedCategory = 'all',
    this.searchQuery = '',
    this.sortBy,
    this.sortOrder,
    this.modifiedAfter,
    this.modifiedBefore,
    this.highlightedProductId,
    this.favoriteIds = const {},
    this.cartCount = 0,
    this.total = 0,
    this.hasMore = false,
    this.isSearching = false,
    this.isLoadingMore = false,
    this.isOffline = false,
    this.errorMessage,
  });

  final ProductsStatus status;
  final List<Product> products;
  final List<String> categories;
  final String selectedCategory;
  final String searchQuery;
  final String? sortBy;
  final ProductSortOrder? sortOrder;
  final DateTime? modifiedAfter;
  final DateTime? modifiedBefore;
  final int? highlightedProductId;
  final Set<int> favoriteIds;
  final int cartCount;
  final int total;
  final bool hasMore;
  final bool isSearching;
  final bool isLoadingMore;
  final bool isOffline;
  final String? errorMessage;

  int get favoritesCount => favoriteIds.length;

  bool get hasActiveFilters =>
      (sortBy != null && sortBy!.isNotEmpty) ||
      modifiedAfter != null ||
      modifiedBefore != null;

  int get activeHighlightedId =>
      highlightedProductId ?? (products.isNotEmpty ? products.first.id : -1);

  ProductQuery buildQuery({int limit = 10, int skip = 0}) {
    return ProductQuery(
      query: searchQuery,
      category: selectedCategory,
      limit: limit,
      skip: skip,
      sortBy: sortBy,
      order: sortOrder,
      modifiedAfter: modifiedAfter,
      modifiedBefore: modifiedBefore,
      select: ProductQuery.listingSelect,
    );
  }

  Product? byId(int id) {
    for (final p in products) {
      if (p.id == id) return p;
    }
    return products.isNotEmpty ? products.first : null;
  }

  ProductsState copyWith({
    ProductsStatus? status,
    List<Product>? products,
    List<String>? categories,
    String? selectedCategory,
    String? searchQuery,
    String? sortBy,
    ProductSortOrder? sortOrder,
    DateTime? modifiedAfter,
    DateTime? modifiedBefore,
    bool clearSort = false,
    bool clearDateRange = false,
    int? highlightedProductId,
    Set<int>? favoriteIds,
    int? cartCount,
    int? total,
    bool? hasMore,
    bool? isSearching,
    bool? isLoadingMore,
    bool? isOffline,
    String? errorMessage,
  }) {
    return ProductsState(
      status: status ?? this.status,
      products: products ?? this.products,
      categories: categories ?? this.categories,
      selectedCategory: selectedCategory ?? this.selectedCategory,
      searchQuery: searchQuery ?? this.searchQuery,
      sortBy: clearSort ? null : (sortBy ?? this.sortBy),
      sortOrder: clearSort ? null : (sortOrder ?? this.sortOrder),
      modifiedAfter:
          clearDateRange ? null : (modifiedAfter ?? this.modifiedAfter),
      modifiedBefore:
          clearDateRange ? null : (modifiedBefore ?? this.modifiedBefore),
      highlightedProductId: highlightedProductId ?? this.highlightedProductId,
      favoriteIds: favoriteIds ?? this.favoriteIds,
      cartCount: cartCount ?? this.cartCount,
      total: total ?? this.total,
      hasMore: hasMore ?? this.hasMore,
      isSearching: isSearching ?? this.isSearching,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      isOffline: isOffline ?? this.isOffline,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        status,
        products,
        categories,
        selectedCategory,
        searchQuery,
        sortBy,
        sortOrder,
        modifiedAfter,
        modifiedBefore,
        highlightedProductId,
        favoriteIds,
        cartCount,
        total,
        hasMore,
        isSearching,
        isLoadingMore,
        isOffline,
        errorMessage,
      ];
}

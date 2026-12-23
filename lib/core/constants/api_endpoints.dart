/// Centralized API endpoint definitions used across all data sources.
abstract final class ApiEndpoints {
  static const String baseUrl = 'https://dummyjson.com';

  // Products endpoints
  static const String products = '$baseUrl/products';
  static const String productsSearch = '$baseUrl/products/search';
  static const String productCategories = '$baseUrl/products/category-list';
  static String productById(int id) => '$baseUrl/products/$id';
  static String productsByCategory(String category) =>
      '$baseUrl/products/category/${Uri.encodeComponent(category)}';
  // Carts endpoints
  static const String carts = '$baseUrl/carts';
  static String cartById(int id) => '$baseUrl/carts/$id';
}

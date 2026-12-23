import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:machinetest/core/core.dart';
import 'package:machinetest/features/cart/cart.dart';
import 'package:machinetest/features/products/products.dart';
import 'package:machinetest/main.dart';

class _TestCartRepository implements CartRepository {
  @override
  Future<CartsPageResult> getCarts({
    int limit = 10,
    int skip = 0,
    bool forceRefresh = false,
    CancelToken? cancelToken,
  }) async {
    return CartsPageResult(
      carts: const [
        Cart(
          id: 1,
          userId: 1,
          total: 119.96,
          discountedTotal: 105.41,
          totalProducts: 1,
          totalQuantity: 4,
          products: [
            CartItem(
              id: 162,
              title: 'Blue Frock',
              price: 29.99,
              quantity: 4,
              total: 119.96,
              discountPercentage: 12.13,
              discountedTotal: 105.41,
              thumbnail: '',
            ),
          ],
        ),
      ],
      total: 1,
      skip: skip,
    );
  }

  @override
  Future<Cart> getCartById(int id, {CancelToken? cancelToken}) async {
    final page = await getCarts();
    return page.carts.firstWhere((c) => c.id == id);
  }
}

class _TestProductRepository implements ProductRepository {
  _TestProductRepository({this.shouldFail = false, this.gate});

  bool shouldFail;
  Completer<void>? gate;
  final List<Product> _items = const [
    Product(
      id: 1,
      title: 'Tape Winter Coat',
      description: 'Insulated winter coat.',
      category: 'mens-shirts',
      price: 235.0,
      discountPercentage: 20.0,
      rating: 4.9,
      stock: 42,
      brand: 'NordicWear',
      sku: 'NW-001',
      warrantyInformation: '1 year warranty',
      shippingInformation: 'Ships in 3-5 business days across regions',
      availabilityStatus: 'In Stock',
      returnPolicy: '30 days return',
      minimumOrderQuantity: 1,
      tags: ['winter', 'coat'],
      thumbnail: '',
      images: ['img_1', 'img_2'],
      reviews: [
        ProductReview(
          rating: 5,
          comment: 'Warm and comfortable.',
          reviewerName: 'Alex',
          date: '2025-05-01',
        ),
      ],
    ),
    Product(
      id: 2,
      title: 'Arctic Shield Jacket',
      description: 'Waterproof shell jacket.',
      category: 'tops',
      price: 219.0,
      discountPercentage: 31.0,
      rating: 4.8,
      stock: 19,
      brand: 'ArcticGear',
      thumbnail: '',
      images: [],
    ),
  ];

  @override
  Future<ProductsResult> getProducts({
    ProductQuery productQuery = const ProductQuery(),
    bool forceRefresh = false,
    CancelToken? cancelToken,
  }) async {
    if (gate != null && !gate!.isCompleted) {
      await gate!.future;
    }
    if (shouldFail) throw const NetworkFailure('No internet connection.');
    final q = productQuery.normalizedQuery;
    final filtered = _items.where((p) {
      final catOk =
          productQuery.category == 'all' || p.category == productQuery.category;
      final qOk = q.isEmpty || p.title.toLowerCase().contains(q);
      return catOk && qOk;
    }).toList();
    if (productQuery.sortBy == 'title') {
      final dir = productQuery.order == ProductSortOrder.desc ? -1 : 1;
      filtered.sort((a, b) => a.title.compareTo(b.title) * dir);
    }
    final end =
        (productQuery.skip + productQuery.limit).clamp(0, filtered.length);
    final slice = productQuery.skip < filtered.length
        ? filtered.sublist(productQuery.skip, end)
        : <Product>[];
    return ProductsResult(
      products: slice,
      total: filtered.length,
      skip: productQuery.skip,
    );
  }

  @override
  Future<Product> getProductById(int id, {CancelToken? cancelToken}) async =>
      _items.firstWhere((p) => p.id == id);

  @override
  Future<List<String>> getCategories({CancelToken? cancelToken}) async =>
      ['mens-shirts', 'tops'];

  @override
  Future<void> clearCache() async {}
}

void main() {
  testWidgets('Listing, floating nav, and Product Details render cleanly offline',
      (WidgetTester tester) async {
    addTearDown(AppToast.dismiss);
    final repo = _TestProductRepository();
    await tester.pumpWidget(
      MyApp(
        productRepository: repo,
        cartRepository: _TestCartRepository(),
      ),
    );
    await tester.pumpAndSettle();

    // Product listing fields + floating nav
    expect(find.text('Tape Winter Coat'), findsOneWidget);
    expect(find.text('Mens Shirts'), findsWidgets);
    expect(find.text('4.9'), findsOneWidget);
    expect(find.text('\$235.00'), findsWidgets);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Shop'), findsOneWidget);
    expect(find.text('Cart'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);

    // Navigate to Shop tab
    await tester.tap(find.text('Shop'));
    await tester.pumpAndSettle();
    expect(find.text('Products'), findsOneWidget);

    // Open Product Details via MaterialPageRoute
    await tester.tap(find.text('Tape Winter Coat'));
    await tester.pumpAndSettle();
    expect(find.text('Overview'), findsOneWidget);
    expect(find.text('NordicWear'), findsOneWidget);
    expect(find.text('In Stock (42)'), findsOneWidget);
    expect(find.text('-20%'), findsOneWidget);
    expect(find.text('Add to cart'), findsOneWidget);
    expect(find.text('Buy Now'), findsOneWidget);

    // Multi-image gallery counter badge
    expect(find.text('1 / 2'), findsOneWidget);

    // Shipping & Warranty bento cards share identical top alignment and height
    final shippingBox = tester.getRect(
      find.ancestor(
        of: find.text('Shipping'),
        matching: find.byType(Container),
      ).first,
    );
    final warrantyBox = tester.getRect(
      find.ancestor(
        of: find.text('Warranty'),
        matching: find.byType(Container),
      ).first,
    );
    expect(shippingBox.top, warrantyBox.top);
    expect(shippingBox.height, warrantyBox.height);

    // Ensure Overview body renders above the bottom action bar (not starved).
    final overviewTop = tester.getTopLeft(find.text('Overview')).dy;
    final ctaTop = tester.getTopLeft(find.text('Buy Now')).dy;
    expect(overviewTop, lessThan(150));
    expect(ctaTop, greaterThan(450));

    // Tap Add to cart: verifies animated "Added!" state & top-right toast
    await tester.tap(find.text('Add to cart'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));

    expect(find.text('Added!'), findsOneWidget);
    expect(find.text('Added to Cart'), findsOneWidget);
    final toastRect = tester.getRect(find.text('Added to Cart'));
    expect(toastRect.top, lessThan(120));
    expect(toastRect.right, greaterThan(400));

    // Wait for button reset + toast auto-dismiss, then navigate to Cart tab
    await tester.pump(const Duration(seconds: 3));
    await tester.tap(find.byIcon(Icons.arrow_back_rounded));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Cart'));
    await tester.pumpAndSettle();

    expect(find.text('Your Bag'), findsOneWidget);
    expect(find.text('Cart #1'), findsOneWidget);
    await tester.tap(find.text('Cart #1'));
    await tester.pumpAndSettle();
    expect(find.text('Blue Frock'), findsOneWidget);
  });

  testWidgets('Search input queries products and clears via clear button',
      (WidgetTester tester) async {
    final repo = _TestProductRepository();
    await tester.pumpWidget(
      MyApp(
        productRepository: repo,
        cartRepository: _TestCartRepository(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'Arctic');
    await tester.pump(const Duration(milliseconds: 550));
    await tester.pumpAndSettle();

    expect(find.text('Search Results'), findsOneWidget);
    expect(find.text('1 found for "Arctic"'), findsOneWidget);
    expect(find.text('Arctic Shield Jacket'), findsOneWidget);
    expect(find.text('Tape Winter Coat'), findsNothing);

    await tester.tap(find.byTooltip('Clear search'));
    await tester.pumpAndSettle();

    expect(find.text('Special Offers'), findsOneWidget);
    expect(find.text('Tape Winter Coat'), findsOneWidget);

    // Open Sort & Filter sheet and apply sorting
    await tester.tap(find.byTooltip('Filter').first);
    await tester.pumpAndSettle();
    expect(find.text('Sort & Filter'), findsOneWidget);

    await tester.tap(find.text('Title (A–Z)'));
    await tester.tap(find.text('Apply'));
    await tester.pumpAndSettle();

    expect(find.text('Arctic Shield Jacket'), findsOneWidget);
  });

  testWidgets('Shows error state and recovers on Retry tap',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final repo = _TestProductRepository(shouldFail: true);
    await tester.pumpWidget(
      MyApp(
        productRepository: repo,
        cartRepository: _TestCartRepository(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('No internet connection.'), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);

    repo.shouldFail = false;
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();

    expect(find.text('Tape Winter Coat'), findsOneWidget);
  });

  testWidgets('Shows shimmer skeleton while loading and replaces with products',
      (WidgetTester tester) async {
    final gate = Completer<void>();
    final repo = _TestProductRepository(gate: gate);
    await tester.pumpWidget(
      MyApp(
        productRepository: repo,
        cartRepository: _TestCartRepository(),
      ),
    );
    await tester.pump();

    expect(find.byType(ResponsiveProductSkeleton), findsOneWidget);
    expect(find.byType(ProductCardSkeleton), findsWidgets);

    gate.complete();
    await tester.pumpAndSettle();

    expect(find.byType(ResponsiveProductSkeleton), findsNothing);
    expect(find.text('Tape Winter Coat'), findsOneWidget);
  });

  testWidgets('Renders responsive grid on wide web viewport',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final repo = _TestProductRepository();
    await tester.pumpWidget(
      MyApp(
        productRepository: repo,
        cartRepository: _TestCartRepository(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(GridView), findsOneWidget);
  });
}

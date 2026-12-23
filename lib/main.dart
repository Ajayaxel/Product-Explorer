import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/core.dart';
import 'features/cart/cart.dart';
import 'features/navigation/navigation.dart';
import 'features/products/products.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({
    super.key,
    this.productRepository,
    this.cartRepository,
  });

  final ProductRepository? productRepository;
  final CartRepository? cartRepository;

  @override
  Widget build(BuildContext context) {
    final prodRepo = productRepository ??
        ProductRepositoryImpl(
          remoteDataSource: ProductRemoteDataSourceImpl(),
          cacheDataSource: const ProductCacheDataSourceImpl(),
        );
    final crtRepo = cartRepository ??
        CartRepositoryImpl(remoteDataSource: CartRemoteDataSourceImpl());

    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<ProductRepository>.value(value: prodRepo),
        RepositoryProvider<CartRepository>.value(value: crtRepo),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider<NavBloc>(create: (_) => NavBloc()),
          BlocProvider<ProductsBloc>(
            create: (_) => ProductsBloc(
              getProducts: GetProductsUseCase(prodRepo),
              repository: prodRepo,
            )..add(const ProductsStarted()),
          ),
          BlocProvider<CartBloc>(
            create: (_) => CartBloc(getCarts: GetCartsUseCase(crtRepo))
              ..add(const CartStarted()),
          ),
        ],
        child: MaterialApp(
          title: AppConstants.appName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          home: const MainShellPage(),
        ),
      ),
    );
  }
}

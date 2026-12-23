import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/repositories/product_repository.dart';
import '../../domain/usecases/get_products_usecase.dart';
import '../bloc/product_detail_bloc.dart';
import '../bloc/product_detail_event.dart';
import '../bloc/products_bloc.dart';
import '../widgets/overview_body.dart';

/// Product Details page fetching live `/products/{id}` data — under 100 lines.
class ProductOverviewPage extends StatelessWidget {
  const ProductOverviewPage({super.key, required this.productId});

  final int productId;

  @override
  Widget build(BuildContext context) {
    final preview = context.read<ProductsBloc>().state.byId(productId);
    final repo = context.read<ProductRepository>();

    return BlocProvider<ProductDetailBloc>(
      create: (_) => ProductDetailBloc(
        getProductDetail: GetProductDetailUseCase(repo),
        initialProduct: preview,
      )..add(ProductDetailRequested(productId)),
      child: OverviewBody(productId: productId),
    );
  }
}

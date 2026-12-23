import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/core.dart';
import '../../domain/entities/product.dart';
import '../../domain/usecases/get_products_usecase.dart';
import 'product_detail_event.dart';
import 'product_detail_state.dart';

/// Loads live product details from `/products/{id}` with optional initial preview.
class ProductDetailBloc extends Bloc<ProductDetailEvent, ProductDetailState> {
  ProductDetailBloc({
    required this._getProductDetail,
    Product? initialProduct,
  }) : super(
          ProductDetailState(
            status: initialProduct != null
                ? ProductDetailStatus.loaded
                : ProductDetailStatus.loading,
            product: initialProduct,
          ),
        ) {
    on<ProductDetailRequested>(_onRequested);
  }

  final GetProductDetailUseCase _getProductDetail;

  Future<void> _onRequested(
    ProductDetailRequested event,
    Emitter<ProductDetailState> emit,
  ) async {
    if (state.product == null) {
      emit(state.copyWith(status: ProductDetailStatus.loading));
    }
    try {
      final product = await _getProductDetail(event.productId);
      emit(
        state.copyWith(
          status: ProductDetailStatus.loaded,
          product: product,
        ),
      );
    } on Failure catch (failure) {
      if (state.product == null) {
        emit(
          state.copyWith(
            status: ProductDetailStatus.failure,
            errorMessage: failure.message,
          ),
        );
      }
    } catch (_) {
      if (state.product == null) {
        emit(
          state.copyWith(
            status: ProductDetailStatus.failure,
            errorMessage: 'Unable to load product details.',
          ),
        );
      }
    }
  }
}

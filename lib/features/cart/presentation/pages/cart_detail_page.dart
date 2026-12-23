import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/core.dart';
import '../../domain/repositories/cart_repository.dart';
import '../../domain/usecases/get_carts_usecase.dart';
import '../bloc/cart_detail_bloc.dart';
import '../widgets/cart_detail_body.dart';

/// Single cart detail screen fetching `/carts/{id}` — under 100 lines.
class CartDetailPage extends StatelessWidget {
  const CartDetailPage({super.key, required this.cartId});

  final int cartId;

  @override
  Widget build(BuildContext context) {
    final repo = context.read<CartRepository>();

    return BlocProvider<CartDetailBloc>(
      create: (_) => CartDetailBloc(getCartById: GetCartByIdUseCase(repo))
        ..add(CartDetailRequested(cartId)),
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(title: Text('Cart #$cartId')),
        body: CartDetailBody(cartId: cartId),
      ),
    );
  }
}

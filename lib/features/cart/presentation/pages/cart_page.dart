import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/core.dart';
import '../../../products/products.dart';
import '../bloc/cart_bloc.dart';
import '../bloc/cart_event.dart';
import '../bloc/cart_state.dart';
import '../widgets/cart_summary_card.dart';
import '../widgets/local_cart_section.dart';
import 'cart_detail_page.dart';

/// Carts screen (Tab 2) displaying user bag + DummyJSON `/carts` — <= 100 lines.
class CartPage extends StatelessWidget {
  const CartPage({super.key});

  @override
  Widget build(BuildContext context) {
    final cartBloc = context.read<CartBloc>();

    return SafeArea(
      bottom: false,
      child: ResponsiveContainer(
        child: BlocBuilder<CartBloc, CartState>(
          builder: (context, state) {
            return PaginatedScrollView(
              onRefresh: () async => cartBloc.add(const CartRefreshed()),
              onLoadMore: () => cartBloc.add(const CartLoadMoreRequested()),
              child: ListView(
                padding: KPadding.only(
                  left: AppSpacing.lg,
                  right: AppSpacing.lg,
                  top: AppSpacing.sm,
                  bottom: 112,
                ),
                children: [
                  Center(
                    child: const Text(
                      'Carts',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  KSizedBox.h16,

                  LocalCartSection(state: state),
                  SectionHeader(
                    title: 'Customer Carts',
                    subtitle: '${state.total} carts from DummyJSON API',
                  ),
                  KSizedBox.h12,
                  if (state.status == CartStatus.loading)
                    const ResponsiveProductSkeleton(itemCount: 3)
                  else if (state.status == CartStatus.failure)
                    AppErrorView(
                      message: state.errorMessage ?? 'Unable to load carts.',
                      onRetry: () => cartBloc.add(const CartRefreshed()),
                    )
                  else ...[
                    for (final cart in state.carts) ...[
                      CartSummaryCard(
                        cart: cart,
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => CartDetailPage(cartId: cart.id),
                          ),
                        ),
                      ),
                      KSizedBox.h12,
                    ],
                  ],
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

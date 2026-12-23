import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/core.dart';
import '../bloc/cart_bloc.dart';
import '../bloc/cart_event.dart';
import '../bloc/cart_state.dart';

/// Displays items added locally by the user with quantity steppers & subtotal.
class LocalCartSection extends StatelessWidget {
  const LocalCartSection({super.key, required this.state});

  final CartState state;

  @override
  Widget build(BuildContext context) {
    if (state.localItems.isEmpty) {
      return const SizedBox.shrink();
    }

    final bloc = context.read<CartBloc>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: 'Your Bag',
          subtitle: '${state.localItemCount} items • ${state.formattedLocalSubtotal}',
        ),
        KSizedBox.h12,
        ...state.localItems.map(
          (item) => Padding(
            padding: KPadding.bottom12,
            child: Container(
              padding: KPadding.all12,
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: AppRadius.card,
              ),
              child: Row(
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    padding: KPadding.all4,
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: AppRadius.circularSm,
                    ),
                    child: ProductImageView(imageUrl: item.thumbnail),
                  ),
                  KSizedBox.w12,
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        KSizedBox.h4,
                        Text(
                          item.formattedDiscountedTotal,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppColors.priceHighlight,
                          ),
                        ),
                      ],
                    ),
                  ),
                  CircleIconButton(
                    size: 32,
                    iconSize: 16,
                    icon: Icons.remove_rounded,
                    backgroundColor: AppColors.white,
                    onTap: () => bloc.add(
                      CartLocalQuantityChanged(productId: item.id, delta: -1),
                    ),
                  ),
                  KSizedBox.w8,
                  Text(
                    '${item.quantity}',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  KSizedBox.w8,
                  CircleIconButton(
                    size: 32,
                    iconSize: 16,
                    icon: Icons.add_rounded,
                    backgroundColor: AppColors.black,
                    iconColor: AppColors.white,
                    onTap: () => bloc.add(
                      CartLocalQuantityChanged(productId: item.id, delta: 1),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        KSizedBox.h8,
      ],
    );
  }
}

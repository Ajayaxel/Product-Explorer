import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/core.dart';
import '../../../products/products.dart';
import '../widgets/profile_stat_tile.dart';

/// Profile & offline cache management screen — under 100 lines.
class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: ResponsiveContainer(
        child: BlocBuilder<ProductsBloc, ProductsState>(
          buildWhen: (prev, curr) =>
              prev.cartCount != curr.cartCount ||
              prev.favoritesCount != curr.favoritesCount ||
              prev.isOffline != curr.isOffline,
          builder: (context, state) {
            return ListView(
              padding: KPadding.only(
                left: AppSpacing.lg,
                right: AppSpacing.lg,
                top: AppSpacing.lg,
                bottom: 112,
              ),
              children: [
                const CircleAvatar(
                  radius: 36,
                  backgroundColor: AppColors.surface,
                  child: Icon(Icons.person_rounded, size: 36, color: AppColors.black),
                ),
                KSizedBox.h12,
                const Text(
                  'Product Explorer',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                ),
                KSizedBox.h24,
                ProfileStatTile(
                  icon: Icons.shopping_bag_outlined,
                  label: 'Cart Items',
                  value: '${state.cartCount}',
                ),
                KSizedBox.h12,
                ProfileStatTile(
                  icon: Icons.favorite_border_rounded,
                  label: 'Saved Favorites',
                  value: '${state.favoritesCount}',
                ),
                KSizedBox.h12,
                ProfileStatTile(
                  icon: state.isOffline ? Icons.cloud_off : Icons.cloud_done_outlined,
                  label: 'Data Source',
                  value: state.isOffline ? 'Offline Cache' : 'Live API',
                ),
                KSizedBox.h20,
                OutlinedButton.icon(
                  onPressed: () {
                    context.read<ProductsBloc>().add(const ProductsCacheCleared());
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Offline cache cleared')),
                    );
                  },
                  icon: const Icon(Icons.delete_outline_rounded, size: 18),
                  label: const Text('Clear Offline Cache'),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

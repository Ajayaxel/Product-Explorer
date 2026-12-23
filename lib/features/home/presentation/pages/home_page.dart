import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/core.dart';
import '../../../navigation/navigation.dart';
import '../../../products/products.dart';
import '../widgets/category_chips_bar.dart';
import '../widgets/home_header.dart';
import '../widgets/home_search_bar.dart';
import '../widgets/promo_banner_card.dart';

/// Home discovery screen (Screen 1) — under 100 lines with selective BLoC rebuilds.
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final navBloc = context.read<NavBloc>();
    final productsBloc = context.read<ProductsBloc>();

    return SafeArea(
      bottom: false,
      child: ResponsiveContainer(
        child: BlocBuilder<ProductsBloc, ProductsState>(
          buildWhen: (prev, curr) =>
              prev.status != curr.status ||
              prev.products != curr.products ||
              prev.categories != curr.categories ||
              prev.selectedCategory != curr.selectedCategory ||
              prev.searchQuery != curr.searchQuery ||
              prev.sortBy != curr.sortBy ||
              prev.sortOrder != curr.sortOrder ||
              prev.modifiedAfter != curr.modifiedAfter ||
              prev.highlightedProductId != curr.highlightedProductId ||
              prev.isSearching != curr.isSearching ||
              prev.isLoadingMore != curr.isLoadingMore ||
              prev.isOffline != curr.isOffline ||
              prev.errorMessage != curr.errorMessage,
          builder: (context, state) {
            final isSearching = state.searchQuery.trim().isNotEmpty;
            return PaginatedScrollView(
              onRefresh: () async => productsBloc.add(const ProductsRefreshed()),
              onLoadMore: () =>
                  productsBloc.add(const ProductsLoadMoreRequested()),
              child: ListView(
                padding: KPadding.only(
                  left: AppSpacing.lg,
                  right: AppSpacing.lg,
                  top: AppSpacing.sm,
                  bottom: 112,
                ),
                children: [
                  HomeHeader(
                    onNotificationTap: () => AppToast.showTopRight(
                      context,
                      title: 'Special Offers',
                      subtitle: 'New deals available in catalog',
                      icon: Icons.notifications_active_outlined,
                    ),
                    onAvatarTap: () => navBloc.add(const NavTabChanged(3)),
                  ),
                  KSizedBox.h16,
                  HomeSearchBar(
                    query: state.searchQuery,
                    onChanged: (q) => productsBloc.add(ProductsSearchChanged(q)),
                    onSubmitted: (q) =>
                        productsBloc.add(ProductsSearchSubmitted(q)),
                    onCleared: () =>
                        productsBloc.add(const ProductsSearchCleared()),
                    onFilterTap: () => ProductFilterSheet.show(context),
                  ),
                  KSizedBox.h16,
                  CategoryChipsBar(
                    categories: state.categories,
                    selectedCategory: state.selectedCategory,
                    onSelected: (c) =>
                        productsBloc.add(ProductsCategoryChanged(c)),
                  ),
                  if (!isSearching) ...[
                    KSizedBox.h16,
                    PromoBannerCard(
                      onShopNowTap: () => navBloc.add(const NavTabChanged(1)),
                    ),
                  ],
                  KSizedBox.h20,
                  CatalogFeedSection(
                    state: state,
                    onViewAllTap: () => navBloc.add(const NavTabChanged(1)),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/core.dart';
import '../../../home/home.dart';
import '../bloc/products_bloc.dart';
import '../bloc/products_event.dart';
import '../bloc/products_state.dart';
import '../widgets/catalog_feed_section.dart';
import '../widgets/product_filter_sheet.dart';

/// Products catalog screen (Screen 2) — under 100 lines with selective rebuilds.
class ProductsPage extends StatelessWidget {
  const ProductsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final productsBloc = context.read<ProductsBloc>();

    return SafeArea(
      bottom: false,
      child: ResponsiveContainer(
        child: BlocBuilder<ProductsBloc, ProductsState>(
          buildWhen: (prev, curr) =>
              prev.status != curr.status ||
              prev.products != curr.products ||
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
            return PaginatedScrollView(
              onRefresh: () async =>
                  productsBloc.add(const ProductsRefreshed()),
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
            
                  Center(
                    child: const Text(
                      'Products',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  KSizedBox.h16,
                  HomeSearchBar(
                    query: state.searchQuery,
                    onChanged: (q) =>
                        productsBloc.add(ProductsSearchChanged(q)),
                    onSubmitted: (q) =>
                        productsBloc.add(ProductsSearchSubmitted(q)),
                    onCleared: () =>
                        productsBloc.add(const ProductsSearchCleared()),
                    onFilterTap: () => ProductFilterSheet.show(context),
                  ),
                  KSizedBox.h20,
                  CatalogFeedSection(state: state),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/core.dart';
import '../../domain/entities/product_query.dart';
import '../bloc/products_bloc.dart';
import '../bloc/products_event.dart';

/// Monochrome sort (`sortBy` + `order`) and last-modified date (`modifiedAfter`)
/// bottom sheet wired to [ProductsBloc].
class ProductFilterSheet extends StatefulWidget {
  const ProductFilterSheet({
    super.key,
    this.initialSortBy,
    this.initialSortOrder,
    this.initialModifiedAfter,
  });

  final String? initialSortBy;
  final ProductSortOrder? initialSortOrder;
  final DateTime? initialModifiedAfter;

  static Future<void> show(BuildContext context) {
    final bloc = context.read<ProductsBloc>();
    final state = bloc.state;
    return showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.white,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: AppRadius.bottomSheet),
      builder: (_) => BlocProvider.value(
        value: bloc,
        child: ProductFilterSheet(
          initialSortBy: state.sortBy,
          initialSortOrder: state.sortOrder,
          initialModifiedAfter: state.modifiedAfter,
        ),
      ),
    );
  }

  @override
  State<ProductFilterSheet> createState() => _ProductFilterSheetState();
}

class _ProductFilterSheetState extends State<ProductFilterSheet> {
  static const _sortOptions = <(String, String?, ProductSortOrder?)>[
    ('Default', null, null),
    ('Title (A–Z)', 'title', ProductSortOrder.asc),
    ('Title (Z–A)', 'title', ProductSortOrder.desc),
    ('Price: Low–High', 'price', ProductSortOrder.asc),
    ('Price: High–Low', 'price', ProductSortOrder.desc),
    ('Top Rated', 'rating', ProductSortOrder.desc),
  ];

  late String? _sortBy = widget.initialSortBy;
  late ProductSortOrder? _order = widget.initialSortOrder;
  late DateTime? _modifiedAfter = widget.initialModifiedAfter;

  @override
  Widget build(BuildContext context) {
    final datePresets = <(String, DateTime?)>[
      ('Any Time', null),
      ('Since Jun 2026', DateTime.utc(2026, 6, 1)),
      ('Last 30 Days', DateTime.now().toUtc().subtract(const Duration(days: 30))),
    ];

    return SafeArea(
      child: ResponsiveContainer(
        maxWidth: 540,
        child: Padding(
          padding: KPadding.all20,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Sort & Filter',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                  ),
                  CircleIconButton(
                    size: 36,
                    iconSize: 18,
                    icon: Icons.close_rounded,
                    onTap: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
              KSizedBox.h16,
              const Text(
                'Sort By',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
              ),
              KSizedBox.h8,
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: _sortOptions.map((opt) {
                  final selected = _sortBy == opt.$2 && _order == opt.$3;
                  return _FilterChip(
                    label: opt.$1,
                    selected: selected,
                    onTap: () => setState(() {
                      _sortBy = opt.$2;
                      _order = opt.$3;
                    }),
                  );
                }).toList(),
              ),
              KSizedBox.h20,
              const Text(
                'Modified Date',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
              ),
              KSizedBox.h8,
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: datePresets.map((preset) {
                  final selected = (_modifiedAfter == null && preset.$2 == null) ||
                      (_modifiedAfter != null &&
                          preset.$2 != null &&
                          _modifiedAfter!.difference(preset.$2!).inHours.abs() <
                              12);
                  return _FilterChip(
                    label: preset.$1,
                    selected: selected,
                    onTap: () => setState(() => _modifiedAfter = preset.$2),
                  );
                }).toList(),
              ),
              KSizedBox.h24,
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        context
                            .read<ProductsBloc>()
                            .add(const ProductsFilterChanged());
                        Navigator.of(context).pop();
                      },
                      child: const Text('Reset'),
                    ),
                  ),
                  KSizedBox.w12,
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        context.read<ProductsBloc>().add(
                              ProductsFilterChanged(
                                sortBy: _sortBy,
                                order: _order,
                                modifiedAfter: _modifiedAfter,
                              ),
                            );
                        Navigator.of(context).pop();
                      },
                      child: const Text('Apply'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: KPadding.symmetric(h: AppSpacing.md, v: AppSpacing.sm),
        decoration: BoxDecoration(
          color: selected ? AppColors.black : AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.full),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w500,
            color: selected ? AppColors.white : AppColors.textPrimary,
          ),
        ),
      ),
    );
  }
}

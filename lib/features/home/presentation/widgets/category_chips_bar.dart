import 'package:flutter/material.dart';

import '../../../../core/core.dart';

class CategoryChipsBar extends StatelessWidget {
  const CategoryChipsBar({
    super.key,
    required this.categories,
    required this.selectedCategory,
    required this.onSelected,
  });

  final List<String> categories;
  final String selectedCategory;
  final ValueChanged<String> onSelected;

  String _formatLabel(String raw) {
    if (raw == 'all') return 'All';
    return raw
        .split('-')
        .map((w) => w.isEmpty ? w : '${w[0].toUpperCase()}${w.substring(1)}')
        .join(' ');
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        separatorBuilder: (_, _) => KSizedBox.w8,
        itemBuilder: (context, index) {
          final raw = categories[index];
          final isSelected = raw == selectedCategory;

          return GestureDetector(
            onTap: () => onSelected(raw),
            child: AnimatedContainer(
              duration: AppConstants.defaultAnimationDuration,
              padding: KPadding.symmetric(h: AppSpacing.xl, v: AppSpacing.sm),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isSelected ? AppColors.black : AppColors.surface,
                borderRadius: BorderRadius.circular(AppRadius.full),
              ),
              child: Text(
                _formatLabel(raw),
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: isSelected ? AppColors.white : AppColors.textPrimary,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

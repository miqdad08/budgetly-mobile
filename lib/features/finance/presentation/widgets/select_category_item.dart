import 'package:budgetly/features/finance/domain/category.dart';
import 'package:dynamic_icons/dynamic_icons.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/theme.dart';

class SelectCategoryItem extends StatelessWidget {
  final Category category;
  final bool isSelected;
  final Function? onTap;

  const SelectCategoryItem({
    super.key,
    this.onTap,
    required this.isSelected,
    required this.category,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onTap?.call(),
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: isSelected
                  ? AppTheme.secondaryContainer
                  : AppTheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(16),
            ),
            child: DynamicIcons.getIconFromName(
              category.icon,
              color: isSelected ? AppTheme.primary : AppTheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            category.name,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: isSelected
                  ? AppTheme.onSurface
                  : AppTheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

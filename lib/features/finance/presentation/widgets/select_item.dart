import 'package:dynamic_icons/dynamic_icons.dart';
import 'package:flutter/material.dart';
import '../../../../core/theme/theme.dart';

class SelectItem extends StatelessWidget {
  final String icon;
  final String title;
  final String? subtitle;
  final bool isSelected;

  const SelectItem({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    required this.isSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: isSelected
                ? AppTheme.primary.withOpacity(0.15)
                : AppTheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(12),
          ),
          child: DynamicIcons.getIconFromName(
            icon,
            color: isSelected ? AppTheme.primary : AppTheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: isSelected ? AppTheme.primary : AppTheme.onSurface,
                ),
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 4),
                Text(
                  subtitle!,
                  style: TextStyle(
                    fontSize: 13,
                    color: isSelected
                        ? AppTheme.primary.withOpacity(0.7)
                        : AppTheme.onSurfaceVariant,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

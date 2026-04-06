import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/theme.dart';

class EditCategoryItem extends StatelessWidget {
  final Widget? icon;
  final String label;
  final String type;
  final Color iconBgColor;
  final Function()? onEdit;
  final Function()? onDelete;

  const EditCategoryItem({
    super.key,
    required this.icon,
    required this.label,
    required this.iconBgColor,
    required this.type,
    this.onEdit,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(5),
              color: iconBgColor,
            ),
            child: Center(child: icon),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.inter(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF2D3433),
                ),
              ),
              Text(
                type,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.inter(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFF2D3433),
                ),
              ),
            ],
          ),
          Spacer(),
          Row(
            children: [
              if (onEdit != null) ...[
                IconButton(
                  onPressed: () => onEdit?.call(),
                  icon: Icon(Icons.edit),
                  color: AppTheme.primary,
                  iconSize: 18,
                ),
              ],
              if (onDelete != null) ...[
                IconButton(
                  onPressed: () => onDelete?.call(),
                  icon: Icon(Icons.delete),
                  color: AppTheme.error,
                  iconSize: 18,
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

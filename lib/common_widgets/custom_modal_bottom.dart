import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../core/theme/theme.dart';

class CustomModalBottom<T> extends StatelessWidget {
  final List<T> items;
  final String title;
  final Widget Function(BuildContext context, T item, bool isSelected) itemBuilder;
  final ValueChanged<T> onSelected;
  final T? selectedItem;
  final String? emptyMessage;
  final IconData? emptyIcon;

  const CustomModalBottom({
    super.key,
    required this.items,
    required this.title,
    required this.itemBuilder,
    required this.onSelected,
    this.selectedItem,
    this.emptyMessage,
    this.emptyIcon,
  });

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final headerHeight = 80.0;
    final itemHeight = 80.0;
    final padding = 45.0;
    final contentHeight = headerHeight + (items.length * itemHeight) + padding;
    final initialSize = (contentHeight / screenHeight).clamp(0.4, 0.9);

    return DraggableScrollableSheet(
      initialChildSize: initialSize,
      minChildSize: 0.2,
      maxChildSize: 0.9,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            children: [
              _buildHeader(context),
              Expanded(
                child: items.isEmpty
                    ? _buildEmptyState()
                    : ListView.builder(
                  controller: scrollController,
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final item = items[index];
                    final isSelected = selectedItem == item;
                    return _buildItem(
                      context: context,
                      item: item,
                      isSelected: isSelected,
                      onTap: () {
                        onSelected(item);
                        Navigator.pop(context);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Colors.black12, width: 0.5),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const SizedBox(width: 48),
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              letterSpacing: -0.3,
            ),
          ),
          IconButton(
            onPressed: () => context.pop(),
            icon: const Icon(Icons.close, size: 20, color: Colors.black54),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (emptyIcon != null)
            Icon(
              emptyIcon,
              size: 64,
              color: Colors.grey.shade400,
            ),
          const SizedBox(height: 16),
          Text(
            emptyMessage ?? 'No data available',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildItem({
    required BuildContext context,
    required T item,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: isSelected
                ? AppTheme.primary.withOpacity(0.08)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(16),
            border: isSelected
                ? Border.all(color: AppTheme.primary.withOpacity(0.3), width: 1)
                : null,
          ),
          child: Row(
            children: [
              Expanded(child: itemBuilder(context, item, isSelected)),
              if (isSelected) ...[
                const SizedBox(width: 12),
                Icon(Icons.check_circle, color: AppTheme.primary, size: 22),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
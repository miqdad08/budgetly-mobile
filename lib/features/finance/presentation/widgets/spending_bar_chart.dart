import 'package:flutter/material.dart';
import '../../../../core/theme/theme.dart';

class SpendingBarChart extends StatelessWidget {
  final List<double> data; // raw spending amounts (e.g., 125000, 75000)
  final List<String> labels;
  final int highlightIndex;
  final double maxBarHeight; // maximum height of a bar in pixels

  const SpendingBarChart({
    super.key,
    required this.data,
    required this.labels,
    this.highlightIndex = -1,
    this.maxBarHeight = 100, // leaves room for labels (28px in total)
  });

  @override
  Widget build(BuildContext context) {
    // Find the maximum value in the data to normalize heights
    final double maxValue = data.isEmpty
        ? 1
        : data.reduce((a, b) => a > b ? a : b);

    // If all values are zero, avoid division by zero
    final double effectiveMax = maxValue == 0 ? 1 : maxValue;

    return SizedBox(
      height: 128, // total height for bars + labels + spacing
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: List.generate(data.length, (index) {
          final double normalizedHeight =
              (data[index] / effectiveMax) * maxBarHeight;
          final bool isHighlighted = index == highlightIndex;

          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    height: normalizedHeight,
                    decoration: BoxDecoration(
                      color: isHighlighted
                          ? AppTheme.primary
                          : AppTheme.surfaceVariant,
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(20),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    labels[index],
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: isHighlighted
                          ? AppTheme.primary
                          : AppTheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}

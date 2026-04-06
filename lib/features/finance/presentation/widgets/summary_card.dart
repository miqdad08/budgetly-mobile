import 'package:budgetly/core/helpers/helpers.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/theme.dart';

class SummaryCard extends StatelessWidget {
  final String title;
  final double amount;
  final String? trend;
  final bool? trendUp;
  final double? progress;
  final Color backgroundColor;
  final Color textColor;

  const SummaryCard({
    super.key,
    required this.title,
    required this.amount,
    this.trend,
    this.trendUp,
    this.progress,
    required this.backgroundColor,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 280,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(16),
        border: backgroundColor == AppTheme.surfaceContainerLowest
            ? Border.all(color: AppTheme.surfaceVariant)
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                  color: textColor.withOpacity(0.7),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                amount.toCurrency(),
                style: GoogleFonts.manrope(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: textColor,
                ),
              ),
            ],
          ),
          if (trend != null)
            Row(
              children: [
                Icon(
                  trendUp == true ? Icons.trending_up : Icons.trending_down,
                  size: 16,
                  color: textColor,
                ),
                const SizedBox(width: 4),
                Text(
                  trend!,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontSize: 12,
                    color: textColor,
                  ),
                ),
              ],
            ),
          if (progress != null) ...[
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(100),
              child: LinearProgressIndicator(
                value: progress! / 100,
                backgroundColor: AppTheme.primary.withOpacity(0.2),
                color: AppTheme.primary,
                minHeight: 6,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '${progress!.toStringAsFixed(1)}% of monthly budget used',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                fontSize: 12,
                color: textColor.withOpacity(0.7),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

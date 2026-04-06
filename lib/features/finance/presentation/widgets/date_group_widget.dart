import 'package:budgetly/features/finance/presentation/widgets/transaction_item.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/theme.dart';

class DateGroup extends StatelessWidget {
  final String dateLabel;
  final List<TransactionItem> transactions;

  const DateGroup({
    super.key,
    required this.dateLabel,
    required this.transactions,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 8, bottom: 12, top: 8),
          child: Text(
            dateLabel,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.8,
              color: AppTheme.outline,
            ),
          ),
        ),
        Column(children: transactions),
        const SizedBox(height: 8),
      ],
    );
  }
}

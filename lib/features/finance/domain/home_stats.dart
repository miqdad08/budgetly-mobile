import 'package:budgetly/features/finance/domain/transaction.dart';

class HomeStats {
  final double totalBalance;
  final double monthlyIncome;
  final double monthlyExpense;
  final List<double> spendingTrend;
  final List<Transaction> recentTransactions;
  // final double balanceChangePercent;  // computed in the repository

  const HomeStats({
    required this.totalBalance,
    required this.monthlyIncome,
    required this.monthlyExpense,
    required this.spendingTrend,
    required this.recentTransactions,
    // required this.balanceChangePercent,
  });

  // Budget used percentage (based on monthly income)
  double get budgetUsedPercent =>
      monthlyIncome > 0 ? (monthlyExpense / monthlyIncome) * 100 : 0.0;


  // Days until the 1st of next month
  int get nextPaydayDays {
    final now = DateTime.now();
    final nextPayday = DateTime(now.year, now.month + 1, 1);
    return nextPayday.difference(now).inDays;
  }

  // Value for a progress bar (clamped between 0 and 1)
  double get progressValue =>
      (budgetUsedPercent / 100).clamp(0.0, 1.0);
}
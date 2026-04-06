import 'package:budgetly/common_widgets/custom_button.dart';
import 'package:budgetly/features/finance/domain/home_stats.dart';
import 'package:budgetly/features/finance/domain/transaction.dart';
import 'package:budgetly/features/finance/presentation/bloc/home_bloc/home_bloc.dart';
import 'package:budgetly/features/finance/presentation/transaction_detail_page.dart';
import 'package:budgetly/features/finance/presentation/widgets/spending_bar_chart.dart';
import 'package:budgetly/features/finance/presentation/widgets/summary_card.dart';
import 'package:budgetly/features/finance/presentation/widgets/transaction_item.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:logger/logger.dart';

import '../../../common_widgets/custom_app_bar.dart';
import '../../../core/helpers/helpers.dart';
import '../../../core/theme/theme.dart';
import '../../auth/presentation/bloc/auth_bloc.dart';
import 'add_transaction_page.dart';

class HomePage extends StatefulWidget {
  final Function? onEdit;

  static const routeName = "home-page";

  const HomePage({super.key, this.onEdit});

  @override
  State<HomePage> createState() => HomePageState();
}

class HomePageState extends State<HomePage> {
  late HomeBloc _homeBloc;

  void refresh() {
    final userId = (context.read<AuthBloc>().state as AuthSuccess).user.id
        .toString();
    context.read<HomeBloc>().add(LoadHomeStats(userId));
  }

  @override
  void initState() {
    super.initState();
    refresh();
  }

  @override
  Widget build(BuildContext context) {
    final userId = (context.read<AuthBloc>().state as AuthSuccess).user.id;
    return BlocBuilder<HomeBloc, HomeState>(
      builder: (context, state) {
        if (state is HomeError) {
          Logger().e("error ${state.message}");
        }
        if (state is HomeLoaded) {
          return Scaffold(
            backgroundColor: AppTheme.surface,
            appBar: CustomAppBar(title: 'Budgetly'),
            body: SafeArea(
              child: RefreshIndicator(
                onRefresh: () async {
                  context.read<HomeBloc>().add(
                    LoadHomeStats(userId.toString()),
                  );
                },
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 8),
                      const GreetingSection(),
                      const SizedBox(height: 24),
                      SummaryCardsScroll(stats: state.stats),
                      const SizedBox(height: 32),
                      SpendingTrendsSection(
                        spendingTrends: state.stats.spendingTrend,
                      ),
                      const SizedBox(height: 32),
                      RecentActivitySection(
                        onEdit: () => widget.onEdit?.call(),
                        transactions: state.stats.recentTransactions,
                      ),
                      const SizedBox(height: 24),
                      CustomButton(
                        onPressed: () async {
                          final result = await context.push(
                            "/${AddTransactionPage.routeName}",
                          );
                          if (result == true) refresh();
                        },
                        text: "Add Transaction",
                      ),
                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ),
            ),
          );
        }
        return Scaffold(body: Center(child: CircularProgressIndicator()));
      },
    );
  }
}

class GreetingSection extends StatelessWidget {
  const GreetingSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Welcome back',
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
            letterSpacing: 2,
            color: AppTheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 4),
        BlocBuilder<AuthBloc, AuthState>(
          builder: (context, state) {
            return Text(
              state is AuthSuccess
                  ? '${getGreeting()}, ${state.user.name}'
                  : '-',
              style: GoogleFonts.manrope(
                fontSize: 30,
                fontWeight: FontWeight.w800,
                color: AppTheme.onSurface,
              ),
            );
          },
        ),
      ],
    );
  }

  String getGreeting() {
    var hour = DateTime.now().hour;
    if (hour < 12) {
      return 'Good Morning';
    } else if (hour < 18) {
      return 'Good Afternoon';
    } else {
      return 'Good Evening';
    }
  }
}

class SummaryCardsScroll extends StatelessWidget {
  final HomeStats stats;

  const SummaryCardsScroll({super.key, required this.stats});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 200,
      child: ListView(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        children: [
          SummaryCard(
            title: 'Total Balance',
            amount: stats.totalBalance,
            trend: '+12% from last month',
            trendUp: true,
            backgroundColor: AppTheme.primaryContainer,
            textColor: AppTheme.primary,
          ),
          SizedBox(width: 16),
          SummaryCard(
            title: 'Monthly Income',
            amount: stats.monthlyIncome,
            trend: 'Next payday in ${stats.nextPaydayDays} days',
            trendUp: false,
            backgroundColor: AppTheme.surfaceContainerLowest,
            textColor: AppTheme.primary,
          ),
          SizedBox(width: 16),
          SummaryCard(
            title: 'Monthly Expenses',
            amount: stats.monthlyExpense,
            progress: stats.budgetUsedPercent,
            backgroundColor: AppTheme.surfaceContainerLow,
            textColor: AppTheme.onSurface,
          ),
        ],
      ),
    );
  }
}

class RecentActivitySection extends StatelessWidget {
  final List<Transaction> transactions;
  final Function? onEdit;

  const RecentActivitySection({
    super.key,
    required this.transactions,
    this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Recent Activity',
              style: GoogleFonts.manrope(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppTheme.onSurface,
              ),
            ),
            TextButton(
              onPressed: () => onEdit?.call(),
              child: const Text(
                'See All',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.primary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Column(
          children: transactions
              .take(transactions.length)
              .map(
                (tx) => TransactionItem(
                  onTap: (){
                    context.push("/${TransactionDetailsPage.routeName}", extra: tx);
                  },
                  icon: tx.categoryIcon.orEmpty,
                  iconColor: tx.categoryColor.orEmpty,
                  title: tx.notes?.isNotEmpty == true
                      ? tx.notes!
                      : tx.categoryName ?? 'Uncategorized',
                  category: tx.categoryName ?? 'Uncategorized',
                  time: formatDate(tx.date),
                  amount: tx.type == 'income' ? tx.amount : -tx.amount,
                ),
              )
              .toList(),
        ),
      ],
    );
  }
}

class SpendingTrendsSection extends StatelessWidget {
  final List<double> spendingTrends;

  const SpendingTrendsSection({super.key, required this.spendingTrends});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();

    final last7Days = List.generate(7, (i) {
      final date = now.subtract(Duration(days: 6 - i));
      return date;
    });

    final labels = last7Days.map((date) {
      const dayNames = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
      return dayNames[date.weekday - 1];
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Spending Trends',
              style: GoogleFonts.manrope(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppTheme.onSurface,
              ),
            ),
            Text(
              'Last 7 Days',
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                fontSize: 10,
                color: AppTheme.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: AppTheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(16),
          ),
          child: SpendingBarChart(
            data: [
              spendingTrends[0],
              spendingTrends[1],
              spendingTrends[2],
              spendingTrends[3],
              spendingTrends[4],
              spendingTrends[5],
              spendingTrends[6],
            ],
            labels: labels,
            highlightIndex: 6,
          ),
        ),
      ],
    );
  }
}

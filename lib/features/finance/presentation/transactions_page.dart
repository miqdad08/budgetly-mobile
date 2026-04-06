import 'package:budgetly/features/finance/presentation/add_transaction_page.dart';
import 'package:budgetly/features/finance/presentation/transaction_detail_page.dart';
import 'package:budgetly/features/finance/presentation/widgets/date_group_widget.dart';
import 'package:budgetly/features/finance/presentation/widgets/select_item.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../../common_widgets/custom_app_bar.dart';
import '../../../common_widgets/custom_modal_bottom.dart';
import '../../../core/helpers/debouncer.dart';
import '../../../core/helpers/helpers.dart';
import '../../../core/theme/theme.dart';
import '../../auth/presentation/bloc/auth_bloc.dart';
import '../domain/category.dart';
import '../domain/transaction.dart';
import 'bloc/transactions_bloc/transactions_bloc.dart';
import 'widgets/transaction_item.dart';

class TransactionsPage extends StatefulWidget {
  const TransactionsPage({super.key});

  @override
  State<TransactionsPage> createState() => TransactionsPageState();
}

class TransactionsPageState extends State<TransactionsPage> {
  void refresh() {
    final userId = (context.read<AuthBloc>().state as AuthSuccess).user.id
        .toString();
    context.read<TransactionsBloc>().add(LoadTransactions(userId: userId));
  }

  DateTime? _selectedMonth;
  Category? _selectedCategory;
  String? _searchQuery;
  final _debouncer = Debouncer(delay: const Duration(milliseconds: 500));

  @override
  void initState() {
    super.initState();
    refresh();
  }

  @override
  void dispose() {
    super.dispose();
    _debouncer.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.surface,
      appBar: const CustomAppBar(title: 'Budgetly'),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final result = await context.push("/${AddTransactionPage.routeName}");
          if (result == true) refresh();
        },
        backgroundColor: AppTheme.primary,
        shape: CircleBorder(),
        child: const Icon(Icons.add, color: AppTheme.surfaceContainerHigh),
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            _applyFilters();
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 80),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Transactions',
                  style: GoogleFonts.manrope(
                    fontSize: 32,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.onSurface,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Review your botanical spending ecosystem.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppTheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 24),

                BlocBuilder<TransactionsBloc, TransactionsState>(
                  builder: (context, state) {
                    final categories = state is TransactionsLoaded
                        ? state.categories
                        : <Category>[];
                    return Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: GestureDetector(
                                onTap: () {
                                  if (state is TransactionsLoaded) {
                                    _showMonthPicker(state.allMonths);
                                  }
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 14,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppTheme.surfaceContainerHigh,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        _selectedMonth != null
                                            ? DateFormat(
                                                'MMMM yyyy',
                                              ).format(_selectedMonth!)
                                            : "Select Month",
                                        style: Theme.of(context)
                                            .textTheme
                                            .labelLarge
                                            ?.copyWith(
                                              fontWeight: FontWeight.bold,
                                              letterSpacing: 1,
                                              color: AppTheme.onSurface,
                                            ),
                                      ),
                                      const Icon(
                                        Icons.expand_more,
                                        color: AppTheme.onSurfaceVariant,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            GestureDetector(
                              onTap: () => _showCategoryFilter(categories),
                              child: Container(
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: _selectedCategory != null
                                      ? AppTheme.primary
                                      : AppTheme.primaryContainer,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(
                                  Icons.tune,
                                  color: _selectedCategory != null
                                      ? AppTheme.onPrimary
                                      : AppTheme.primary,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        TextField(
                          onChanged: (v) {
                            _debouncer.run(() {
                              _searchQuery = v;
                              _applyFilters();
                            });
                          },
                          decoration: InputDecoration(
                            hintText: 'Search notes...',
                            prefixIcon: const Icon(
                              Icons.search,
                              color: AppTheme.onSurfaceVariant,
                            ),
                            filled: true,
                            fillColor: AppTheme.surfaceContainerLow,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(
                                color: AppTheme.primary,
                                width: 1,
                              ),
                            ),
                            hintStyle: const TextStyle(color: AppTheme.outline),
                          ),
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 32),

                BlocBuilder<TransactionsBloc, TransactionsState>(
                  builder: (context, state) {
                    if (state is TransactionsLoading) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (state is TransactionsError) {
                      return Center(child: Text(state.message));
                    }
                    if (state is TransactionsLoaded) {
                      if (state.transactions.isEmpty) {
                        return const Center(
                          child: Text('No transactions found.'),
                        );
                      }

                      final grouped = <String, List<Transaction>>{};
                      for (final tx in state.transactions) {
                        grouped
                            .putIfAbsent(_getDateKey(tx.date), () => [])
                            .add(tx);
                      }
                      final sortedKeys = grouped.keys.toList()
                        ..sort(
                          (a, b) => grouped[b]!.first.date.compareTo(
                            grouped[a]!.first.date,
                          ),
                        );

                      return Column(
                        children: sortedKeys.map((label) {
                          final txs = grouped[label]!
                            ..sort(
                              (a, b) => b.createdAt.compareTo(a.createdAt),
                            );
                          return DateGroup(
                            dateLabel: label,
                            transactions: txs
                                .map(
                                  (tx) => TransactionItem(
                                    onTap: () => context.push(
                                      "/${TransactionDetailsPage.routeName}",
                                      extra: tx,
                                    ),
                                    icon: tx.categoryIcon,
                                    iconColor: tx.categoryColor.orEmpty,
                                    title: tx.notes?.isNotEmpty == true
                                        ? tx.notes!
                                        : tx.categoryName ?? 'Uncategorized',
                                    category:
                                        tx.categoryName ?? 'Uncategorized',
                                    time: formatTime(tx.createdAt),
                                    amount: tx.type == 'income'
                                        ? tx.amount
                                        : -tx.amount,
                                  ),
                                )
                                .toList(),
                          );
                        }).toList(),
                      );
                    }
                    return const SizedBox();
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _applyFilters() => context.read<TransactionsBloc>().add(
    FilterTransactions(
      month: _selectedMonth,
      categoryId: _selectedCategory?.id,
      search: _searchQuery,
    ),
  );

  String _getDateKey(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final d = DateTime(date.year, date.month, date.day);
    if (d == today) return 'Today, ${DateFormat('MMM d').format(date)}';
    if (d == yesterday) return 'Yesterday, ${DateFormat('MMM d').format(date)}';
    return DateFormat('EEEE, MMM d').format(date);
  }

  void _showMonthPicker(List<DateTime> allMonths) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => CustomModalBottom<DateTime>(
        items: allMonths,
        title: 'Select Month',
        selectedItem: _selectedMonth,
        onSelected: (month) {
          setState(() {
            _selectedMonth = _selectedMonth == month ? null : month;
          });
          _applyFilters();
        },
        itemBuilder: (context, month, isSelected) {
          return Text(
            DateFormat('MMMM yyyy').format(month),
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              fontWeight: FontWeight.w600,
              color: AppTheme.onSurfaceVariant,
            ),
          );
        },
      ),
    );
  }

  void _showCategoryFilter(List<Category> categories) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => CustomModalBottom<Category>(
        items: categories,
        title: 'Select Category',
        selectedItem: _selectedCategory,
        onSelected: (category) {
          setState(() {
            _selectedCategory = _selectedCategory == category ? null : category;
          });
          _applyFilters();
        },
        itemBuilder: (context, category, isSelected) => SelectItem(
          icon: category.icon,
          title: category.name,
          subtitle: category.type == 'income' ? 'Income' : 'Expense',
          isSelected: isSelected,
        ),
      ),
    );
  }
}

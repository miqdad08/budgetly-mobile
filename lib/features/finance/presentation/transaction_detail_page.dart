import 'package:budgetly/common_widgets/custom_button.dart';
import 'package:budgetly/core/helpers/helpers.dart';
import 'package:dynamic_icons/dynamic_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../common_widgets/custom_app_bar.dart';
import '../../../core/helpers/loading.dart';
import '../../../core/theme/theme.dart';
import '../../auth/presentation/bloc/auth_bloc.dart';
import '../../main_nav/main_nav.dart';
import '../domain/transaction.dart';
import 'add_transaction_page.dart';
import 'bloc/transaction_detail_bloc/transaction_detail_bloc.dart';

class TransactionDetailsPage extends StatelessWidget {
  static const String routeName = 'transaction-details';
  final Transaction transaction;

  const TransactionDetailsPage({super.key, required this.transaction});

  @override
  Widget build(BuildContext context) {
    final userId = (context.read<AuthBloc>().state as AuthSuccess).user.id;
    return BlocProvider(
      create: (_) => TransactionDetailBloc(),
      child: TransactionDetailsView(transaction: transaction, userId: userId),
    );
  }
}

class TransactionDetailsView extends StatefulWidget {
  final Transaction transaction;
  final int userId;

  const TransactionDetailsView({
    super.key,
    required this.transaction,
    required this.userId,
  });

  @override
  State<TransactionDetailsView> createState() => _TransactionDetailsViewState();
}

class _TransactionDetailsViewState extends State<TransactionDetailsView> {
  ProgressBar? _sendingMsgProgressBar;

  @override
  void initState() {
    super.initState();
    _sendingMsgProgressBar = ProgressBar();
  }

  @override
  void dispose() {
    super.dispose();
    _sendingMsgProgressBar?.hide();
  }

  void showSendingProgressBar() {
    _sendingMsgProgressBar?.show(context);
  }

  void hideSendingProgressBar() {
    _sendingMsgProgressBar?.hide();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<TransactionDetailBloc, TransactionDetailState>(
      listener: (context, state) {
        if (state is TransactionDetailSuccess) {
          hideSendingProgressBar();
          context.push('/${MainPage.routeName}');
        }
        if (state is TransactionDetailLoading) {
          showSendingProgressBar();
        }
        if (state is TransactionDetailFailure) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(state.message)));
        }
      },
      builder: (context, state) {
        final isLoading = state is TransactionDetailLoading;
        return Scaffold(
          backgroundColor: AppTheme.surface,
          appBar: CustomAppBar(
            title: "Transaction Details",
            showBackButton: true,
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  const SizedBox(height: 16),
                  const SizedBox(height: 32),
                  _buildAmountHero(
                    widget.transaction.type == 'income'
                        ? widget.transaction.amount
                        : -widget.transaction.amount,
                  ),
                  const SizedBox(height: 48),
                  _buildDetailsTable(),
                  const SizedBox(height: 48),
                  CustomButton(
                    onPressed: isLoading
                        ? null
                        : () => _navigateToEdit(context),
                    text: 'Edit Transaction',
                    backgroundColor: AppTheme.secondaryContainer,
                    textColor: AppTheme.primary,
                    prefixIcon: Icons.edit,
                  ),
                  const SizedBox(height: 16),
                  CustomButton(
                    onPressed: isLoading
                        ? null
                        : () => _showDeleteConfirmation(context),
                    text: 'Delete Transaction',
                    backgroundColor: AppTheme.error.withOpacity(0.15),
                    textColor: AppTheme.error,
                    prefixIcon: Icons.delete,
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _navigateToEdit(BuildContext context) async {
    final result = await context.push(
      "/${AddTransactionPage.routeName}",
      extra: widget.transaction,
    );
    if (result == true && context.canPop()) {
      context.pop(true);
    }
  }

  void _showDeleteConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Transaction'),
        content: const Text(
          'Are you sure you want to delete this transaction? This action cannot be undone.',
        ),
        actions: [
          TextButton(onPressed: () => ctx.pop(), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              ctx.pop();
              context.read<TransactionDetailBloc>().add(
                DeleteTransaction(widget.transaction.id, widget.userId),
              );
            },
            style: TextButton.styleFrom(foregroundColor: AppTheme.error),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  Widget _buildAmountHero(double amount) {
    final isIncome = amount > 0;
    final amountText = isIncome
        ? '+${amount.toCurrency()}'
        : amount.toCurrency();
    return Center(
      child: Text(
        amountText,
        style: GoogleFonts.manrope(
          fontSize: 48,
          fontWeight: FontWeight.w800,
          color: isIncome ? AppTheme.primary : AppTheme.error,
          letterSpacing: -0.5,
        ),
      ),
    );
  }

  Widget _buildDetailsTable() {
    return Container(
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: AppTheme.surfaceContainerHigh, width: 1),
          bottom: BorderSide(color: AppTheme.surfaceContainerHigh, width: 1),
        ),
      ),
      child: Column(
        children: [
          _DetailRow(
            label: 'Category',
            valueWidget: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: Color(
                      widget.transaction.categoryColor.toColor,
                    ).withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                  child: DynamicIcons.getIconFromName(
                    widget.transaction.categoryIcon.orEmpty,
                    size: 18,
                    color: Color(widget.transaction.categoryColor.toColor),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  widget.transaction.categoryName.orEmpty,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
          _DetailRow(
            label: 'Account',
            valueWidget: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: AppTheme.secondaryContainer,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    widget.transaction.accountType == 'bank'
                        ? Icons.account_balance
                        : widget.transaction.accountType == 'e-wallet'
                        ? Icons.account_balance_wallet
                        : Icons.payments,
                    size: 18,
                    color: AppTheme.primary,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  widget.transaction.accountName.orEmpty,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppTheme.onSurface,
                  ),
                ),
              ],
            ),
          ),
          _DetailRow(
            label: 'Date',
            valueText: formatDateTime(widget.transaction.date),
          ),
          _DetailRow(
            label: 'Time',
            valueText: formatTime(widget.transaction.createdAt),
          ),
          _DetailRow(
            label: 'Notes',
            valueText: '"${widget.transaction.notes}"',
            isNotes: true,
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String? valueText;
  final Widget? valueWidget;
  final bool isNotes;

  const _DetailRow({
    required this.label,
    this.valueText,
    this.valueWidget,
    this.isNotes = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Row(
        crossAxisAlignment: isNotes
            ? CrossAxisAlignment.start
            : CrossAxisAlignment.center,
        children: [
          Expanded(
            flex: 1,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: AppTheme.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Align(
              alignment: Alignment.centerRight,
              child:
                  valueWidget ??
                  Text(
                    valueText ?? '',
                    textAlign: TextAlign.right,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      fontStyle: isNotes ? FontStyle.italic : FontStyle.normal,
                      color: isNotes ? AppTheme.primary : AppTheme.onSurface,
                    ),
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

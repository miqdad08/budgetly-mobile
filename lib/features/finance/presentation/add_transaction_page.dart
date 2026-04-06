import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../common_widgets/custom_app_bar.dart';
import '../../../common_widgets/custom_button.dart';
import '../../../common_widgets/custom_date_picker.dart';
import '../../../common_widgets/custom_modal_bottom.dart';
import '../../../core/helpers/helpers.dart';
import '../../../core/theme/theme.dart';
import '../../auth/presentation/bloc/auth_bloc.dart';
import '../../main_nav/main_nav.dart';
import '../domain/account.dart';
import '../domain/category.dart';
import '../domain/transaction.dart';
import '../domain/transaction_param.dart';
import 'bloc/add_transaction_bloc/add_transaction_bloc.dart';
import 'widgets/select_category_item.dart';
import 'widgets/select_item.dart';

class AddTransactionPage extends StatefulWidget {
  final Transaction? transaction;
  static const routeName = 'add-transaction';

  const AddTransactionPage({super.key, this.transaction});

  @override
  State<AddTransactionPage> createState() => _AddTransactionPageState();
}

class _AddTransactionPageState extends State<AddTransactionPage> {
  final _amountController = TextEditingController();
  final _notesController = TextEditingController();
  TransactionType _type = TransactionType.expense;
  DateTime _date = DateTime.now();
  Account? _selectedAccount;
  Category? _selectedCategory;
  bool _isValid = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() {
    final userId = (context.read<AuthBloc>().state as AuthSuccess).user.id
        .toString();
    final type = widget.transaction?.type ?? 'expense';
    context.read<AddTransactionBloc>().add(
      GetUserData(
        userId: userId,
        categoryType: type,
        existingTx: widget.transaction,
      ),
    );
  }

  void _checkValid() {
    setState(() {
      _isValid =
          _amountController.text.isNotEmpty &&
          _selectedAccount != null &&
          _selectedCategory != null;
    });
  }

  void switchTransactionType(TransactionType type) {
    setState(() => _type = type);
    context.read<AddTransactionBloc>().add(
      GetUserData(
        userId: (context.read<AuthBloc>().state as AuthSuccess).user.id
            .toString(),
        categoryType: type.name,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final userId = (context.read<AuthBloc>().state as AuthSuccess).user.id;
    return BlocConsumer<AddTransactionBloc, AddTransactionState>(
      listener: (context, state) {
        if (state is AddTransactionFailure) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(state.message)));
        }
        if (state is AddTransactionSuccess) {
          context.push("/${MainPage.routeName}", extra: 1);
        }
        if (state is LoadUserData) {
          setState(() {
            if (state.existingTx != null) {
              _amountController.text = state.existingTx!.amount.toCurrencyWithoutSymbol();
              _date = state.existingTx!.date;
              _notesController.text = state.existingTx!.notes ?? '';
              _type = state.existingTx!.type == 'income'
                  ? TransactionType.income
                  : TransactionType.expense;
              _selectedAccount = state.accounts.firstWhere(
                (a) => a.id == state.existingTx!.accountId,
                orElse: () => state.accounts.first,
              );
              _selectedCategory = state.categories.firstWhere(
                (c) => c.id == state.existingTx!.categoryId,
                orElse: () => state.categories.first,
              );
            } else {
              if (_selectedAccount == null && state.accounts.isNotEmpty) {
                _selectedAccount = state.accounts.first;
              }
              if (_selectedCategory == null && state.categories.isNotEmpty) {
                _selectedCategory = state.categories.first;
              }
            }
            _checkValid();
          });
        }
      },
      builder: (context, state) {
        final isLoading = state is AddTransactionLoading;
        final categories = state is LoadUserData
            ? state.categories
            : <Category>[];
        final accounts = state is LoadUserData ? state.accounts : <Account>[];
        return Scaffold(
          appBar: CustomAppBar(
            title: widget.transaction == null
                ? "New Transaction"
                : "Edit Transaction",
            showBackButton: true,
          ),
          backgroundColor: AppTheme.surface,
          body: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              children: [
                const SizedBox(height: 24),
                _buildToggleSwitch(),
                const SizedBox(height: 32),
                _buildAmountInput(),
                const SizedBox(height: 40),
                _buildCategorySelector(categories, isLoading),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(child: _buildAccountCard(accounts)),
                    const SizedBox(width: 16),
                    Expanded(child: _buildDateCard()),
                  ],
                ),
                const SizedBox(height: 24),
                _buildNotesField(),
                const SizedBox(height: 48),
              ],
            ),
          ),
          bottomNavigationBar: Padding(
            padding: const EdgeInsets.fromLTRB(24, 10, 24, 24),
            child: CustomButton(
              isEnable: _isValid,
              isLoading: isLoading,
              onPressed: _isValid
                  ? () {
                      final rawAmount = _amountController.text
                          .replaceAll('.', '')
                          .replaceAll(',', '.');
                      final amount = double.tryParse(rawAmount) ?? 0;
                      context.read<AddTransactionBloc>().add(
                        AddTransaction(
                          params: TransactionParams(
                            userId: userId.toString(),
                            type: _type.name,
                            amount: amount,
                            categoryId: _selectedCategory!.id,
                            accountId: _selectedAccount!.id,
                            notes: _notesController.text,
                            date: _date,
                            editId: widget.transaction?.id,
                          ),
                        ),
                      );
                    }
                  : null,
              text: 'Save Transaction',
            ),
          ),
        );
      },
    );
  }

  Widget _buildToggleSwitch() => Container(
    width: 280,
    decoration: BoxDecoration(
      color: AppTheme.surfaceContainerLow,
      borderRadius: BorderRadius.circular(100),
    ),
    child: Row(
      children: [
        _toggleButton(TransactionType.expense),
        _toggleButton(TransactionType.income),
      ],
    ),
  );

  Widget _toggleButton(TransactionType type) => Expanded(
    child: GestureDetector(
      onTap: () => switchTransactionType(type),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: _type == type
              ? AppTheme.surfaceContainerLowest
              : Colors.transparent,
          borderRadius: BorderRadius.circular(100),
          boxShadow: _type == type
              ? [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 4,
                  ),
                ]
              : null,
        ),
        child: Text(
          type == TransactionType.expense ? 'Expense' : 'Income',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 14,
            color: _type == type ? AppTheme.primary : AppTheme.onSurfaceVariant,
          ),
        ),
      ),
    ),
  );

  Widget _buildAmountInput() => Column(
    children: [
      Text(
        'AMOUNT',
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
          fontSize: 10,
          letterSpacing: 1.8,
          color: AppTheme.outline,
        ),
      ),
      const SizedBox(height: 8),
      SizedBox(
        width: 200,
        child: TextField(
          autofocus: true,
          controller: _amountController,
          keyboardType: TextInputType.numberWithOptions(decimal: true),
          textAlign: TextAlign.center,
          inputFormatters: [CurrencyInputFormatter()],
          onChanged: (_) => _checkValid(),
          style: GoogleFonts.manrope(
            fontWeight: FontWeight.w800,
            color: AppTheme.onSurface,
          ),
          decoration: InputDecoration(
            prefixText: 'Rp ',
            isDense: true,
            border: InputBorder.none,
            hintText: '0.00',
            hintStyle: TextStyle(color: AppTheme.tertiary.withOpacity(0.5)),
          ),
        ),
      ),
      const SizedBox(height: 12),
      Container(
        width: 80,
        height: 4,
        decoration: BoxDecoration(
          color: AppTheme.primaryContainer.withOpacity(0.3),
          borderRadius: BorderRadius.circular(100),
        ),
      ),
    ],
  );

  Widget _buildCategorySelector(List<Category> categories, bool isLoading) =>
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Category',
            style: GoogleFonts.manrope(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppTheme.onSurface,
            ),
          ),
          const SizedBox(height: 12),
          if (isLoading)
            const Center(child: CircularProgressIndicator())
          else if (categories.isEmpty)
            Text(
              'No categories found.',
              style: TextStyle(fontSize: 14, color: AppTheme.outline),
            )
          else
            SizedBox(
              height: 90,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: categories.length,
                separatorBuilder: (_, __) => const SizedBox(width: 16),
                itemBuilder: (_, i) => SelectCategoryItem(
                  isSelected: _selectedCategory == categories[i],
                  onTap: () => setState(() {
                    _selectedCategory = categories[i];
                    _checkValid();
                  }),
                  category: categories[i],
                ),
              ),
            ),
        ],
      );

  Widget _buildAccountCard(List<Account> accounts) => GestureDetector(
    onTap: () => _showAccountPicker(accounts),
    child: _buildInfoCard(
      'FROM ACCOUNT',
      Icons.account_balance,
      _selectedAccount?.name ?? 'Select account',
    ),
  );

  Widget _buildDateCard() => GestureDetector(
    onTap: () async {
      final picked = await showModalBottomSheet<DateTime>(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (_) => CustomDatePicker(
          initialDate: _date,
          onDateSelected: (d) => Navigator.pop(context, d),
        ),
      );
      if (picked != null) setState(() => _date = picked);
    },
    child: _buildInfoCard(
      'TRANSACTION DATE',
      Icons.calendar_today,
      formatDate(_date),
    ),
  );

  Widget _buildInfoCard(String title, IconData icon, String value) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: AppTheme.surfaceContainerLow,
      borderRadius: BorderRadius.circular(16),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
            fontSize: 10,
            letterSpacing: 1.2,
            color: AppTheme.outline,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Icon(icon, size: 18, color: AppTheme.primary),
            const SizedBox(width: 8),
            Text(
              value,
              style: GoogleFonts.manrope(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: AppTheme.onSurface,
              ),
            ),
          ],
        ),
      ],
    ),
  );

  Widget _buildNotesField() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Padding(
        padding: const EdgeInsets.only(left: 4),
        child: Text(
          'OPTIONAL NOTES',
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
            fontSize: 10,
            letterSpacing: 1.2,
            color: AppTheme.outline,
          ),
        ),
      ),
      const SizedBox(height: 8),
      Container(
        decoration: BoxDecoration(
          color: AppTheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(16),
        ),
        child: TextField(
          controller: _notesController,
          maxLines: 3,
          onChanged: (_) => _checkValid(),
          decoration: InputDecoration(
            hintText: 'What was this for?',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none,
            ),
            contentPadding: const EdgeInsets.all(16),
          ),
        ),
      ),
    ],
  );

  void _showAccountPicker(List<Account> accounts) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => CustomModalBottom<Account>(
        items: accounts,
        title: 'Select Account',
        selectedItem: _selectedAccount,
        onSelected: (acc) => setState(() {
          _selectedAccount = acc;
          _checkValid();
        }),
        emptyMessage: "No accounts found.",
        itemBuilder: (_, acc, isSelected) => SelectItem(
          icon: acc.type == 'bank'
              ? 'account_balance'
              : acc.type == 'e-wallet'
              ? 'account_balance_wallet'
              : 'payments',
          title: acc.name,
          subtitle: acc.balance.toCurrency(),
          isSelected: isSelected,
        ),
      ),
    );
  }
}

enum TransactionType { expense, income }

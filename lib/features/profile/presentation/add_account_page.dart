import 'package:budgetly/common_widgets/custom_app_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../common_widgets/custom_button.dart';
import '../../../core/helpers/helpers.dart';
import '../../../core/theme/theme.dart';
import '../../auth/presentation/bloc/auth_bloc.dart';
import '../../finance/domain/account.dart';
import 'bloc/accounts_bloc/accounts_bloc.dart';

class AddAccountPage extends StatefulWidget {
  static const String routeName = "add-account-page";
  final Account? account;

  const AddAccountPage({super.key, this.account});

  @override
  State<AddAccountPage> createState() => _AddAccountPageState();
}

class _AddAccountPageState extends State<AddAccountPage> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _balanceController = TextEditingController();
  int _selectedTypeIndex = 0;
  final List<String> _accountTypes = ['bank', 'e-wallet', 'wallet'];
  final List<String> _displayTypes = ['Bank', 'E-wallet', 'Cash'];

  @override
  void initState() {
    super.initState();
    if (widget.account != null) {
      _nameController.text = widget.account!.name;
      _balanceController.text = widget.account!.balance.toCurrencyWithoutSymbol();
      final typeIndex = _accountTypes.indexOf(widget.account!.type);
      if (typeIndex != -1) _selectedTypeIndex = typeIndex;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _balanceController.dispose();
    super.dispose();
  }

  void _saveAccount() {
    final name = _nameController.text.trim();
    final balanceText = _balanceController.text.trim();
    final cleanBalance = balanceText.replaceAll('Rp ', '').replaceAll('.', '').replaceAll(',', '.');
    final balance = double.tryParse(cleanBalance) ?? 0.0;
    final type = _accountTypes[_selectedTypeIndex];

    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter account name')),
      );
      return;
    }

    final userId = (context.read<AuthBloc>().state as AuthSuccess).user.id.toString();
    final bloc = context.read<AccountsBloc>();
    if (widget.account != null) {
      // Edit
      bloc.add(UpdateAccount(
        id: widget.account!.id,
        name: name,
        type: type,
        balance: balance,
      ));
    } else {
      // Tambah baru
      bloc.add(AddAccount(
        userId: userId,
        name: name,
        type: type,
        balance: balance,
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AccountsBloc, AccountsState>(
      listener: (context, state) {
        if (state is AccountsOperationSuccess) {
          context.pop(true);
        } else if (state is AccountsFailure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message)),
          );
        }
      },
      child: Scaffold(
        backgroundColor: AppTheme.surface,
        appBar: CustomAppBar(
          title: widget.account == null ? "New Account" : "Edit Account",
          showBackButton: true,
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 24),
                Text(
                  widget.account == null
                      ? 'Set up a new financial account to track your money.'
                      : 'Update your account details.',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    letterSpacing: 1.2,
                    color: AppTheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 32),
                // Nama Akun
                _buildTextField(
                  label: 'Account Name',
                  hint: 'e.g. Main Savings',
                  controller: _nameController,
                ),
                const SizedBox(height: 24),
                // Pilihan Tipe Akun
                _buildTypeSegmented(),
                const SizedBox(height: 24),
                // Saldo Awal
                _buildTextField(
                  label: 'Initial Balance (IDR)',
                  hint: '0.00',
                  controller: _balanceController,
                  isNumber: true,
                  prefixText: 'Rp ',
                ),
                const SizedBox(height: 32),
                // Kartu Motivasi
                _buildMotivationCard(),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
        bottomNavigationBar: Padding(
          padding: const EdgeInsets.fromLTRB(24, 10, 24, 24),
          child: BlocBuilder<AccountsBloc, AccountsState>(
            builder: (context, state) {
              final isLoading = state is AccountsLoading;
              return CustomButton(
                isLoading: isLoading,
                prefixIcon: Icons.save,
                text: widget.account == null ? 'Save Account' : 'Update Account',
                onPressed: _saveAccount,
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required String hint,
    required TextEditingController controller,
    bool isNumber = false,
    String prefixText = '',
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 8, bottom: 8),
          child: Text(
            label.toUpperCase(),
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
              fontSize: 10,
              letterSpacing: 1.2,
              color: AppTheme.onSurfaceVariant,
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: AppTheme.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(16),
          ),
          child: TextField(
            controller: controller,
            keyboardType: isNumber ? TextInputType.number : TextInputType.text,
            style: TextStyle(
              fontSize: 16,
              fontWeight: isNumber ? FontWeight.bold : FontWeight.normal,
              color: AppTheme.onSurface,
            ),
            inputFormatters: [
              if (isNumber) CurrencyInputFormatter(),
            ],
            decoration: InputDecoration(
              hintText: hint,
              prefixText: prefixText,
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTypeSegmented() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 8, bottom: 8),
          child: Text(
            'ACCOUNT TYPE',
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
              fontSize: 10,
              letterSpacing: 1.2,
              color: AppTheme.onSurfaceVariant,
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: AppTheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(100),
          ),
          padding: const EdgeInsets.all(4),
          child: Row(
            children: List.generate(_accountTypes.length, (index) {
              final isSelected = _selectedTypeIndex == index;
              return Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _selectedTypeIndex = index),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppTheme.surfaceContainerLowest
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(100),
                    ),
                    child: Text(
                      _displayTypes[index],
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                        color: isSelected ? AppTheme.primary : AppTheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ],
    );
  }

  Widget _buildMotivationCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppTheme.primaryContainer.withOpacity(0.2),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.primary.withOpacity(0.05)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Financial Cultivation',
            style: GoogleFonts.manrope(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: AppTheme.primary,
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            child: Text(
              'By adding this account, you are creating a new branch in your botanical ledger.',
              style: TextStyle(
                fontSize: 13,
                color: AppTheme.primary.withOpacity(0.7),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
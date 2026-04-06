import 'package:budgetly/common_widgets/custom_app_bar.dart';
import 'package:budgetly/core/helpers/helpers.dart';
import 'package:budgetly/features/profile/presentation/add_account_page.dart';
import 'package:budgetly/features/profile/presentation/add_category_page.dart';
import 'package:budgetly/features/profile/presentation/profile_page.dart';
import 'package:budgetly/features/profile/presentation/widgets/edit_category_item.dart';
import 'package:dynamic_icons/dynamic_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/theme/theme.dart';
import '../../auth/presentation/bloc/auth_bloc.dart';
import '../../finance/domain/account.dart';
import '../../finance/domain/category.dart';
import 'bloc/accounts_bloc/accounts_bloc.dart';
import 'bloc/categories_bloc/categories_bloc.dart';
import 'bloc/profile_bloc/profile_bloc.dart';

class ManageAccountsPage extends StatefulWidget {
  const ManageAccountsPage({super.key});

  @override
  State<ManageAccountsPage> createState() => _ManageAccountsPageState();
}

class _ManageAccountsPageState extends State<ManageAccountsPage> {
  void _refresh() {
    final userId = (context.read<AuthBloc>().state as AuthSuccess).user.id
        .toString();
    context.read<ProfileBloc>().add(LoadProfileData(userId));
  }

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<AccountsBloc, AccountsState>(
          listener: (_, state) {
            if (state is AccountsOperationSuccess) {
              _refresh();
              _showSnackBar('Account saved');
            } else if (state is AccountsFailure) {
              _showSnackBar(state.message);
            }
          },
        ),
        BlocListener<CategoriesBloc, CategoriesState>(
          listener: (_, state) {
            if (state is CategoriesOperationSuccess) {
              _refresh();
              _showSnackBar('Category saved');
            } else if (state is CategoriesFailure) {
              _showSnackBar(state.message);
            }
          },
        ),
      ],
      child: Scaffold(
        appBar: CustomAppBar(title: "Budgetly"),
        body: BlocBuilder<ProfileBloc, ProfileState>(
          builder: (context, state) {
            final isLoading = state is ProfileLoading;
            final error = state is ProfileError ? state.message : '';
            List<Account> accounts = state is ProfileLoaded
                ? state.accounts
                : [];
            List<Category> categories = state is ProfileLoaded
                ? state.categories
                : [];

            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 80),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Manage Accounts\n& Categories',
                    style: GoogleFonts.manrope(
                      fontSize: 32,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.onSurface,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Managing your accounts & categories.',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppTheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 24),
                  AccountsSection(
                    isEdit: true,
                    onEdit: (acc) async {
                      final refreshed = await context.pushNamed(
                        AddAccountPage.routeName,
                        extra: acc,
                      );
                      if (refreshed == true) _refresh();
                    },
                    onDelete: (acc) => _confirmDelete(context, acc),
                    onManage: () => context.pushNamed(AddAccountPage.routeName),
                    accounts: accounts,
                    isLoading: isLoading,
                    errorMessage: error,
                  ),
                  const SizedBox(height: 30),
                  _CategoriesSection(
                    categories: categories,
                    isLoading: isLoading,
                    error: error,
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  void _showSnackBar(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), behavior: SnackBarBehavior.floating),
    );
  }

  void _confirmDelete(BuildContext context, Account account) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Account'),
        content: Text('Delete "${account.name}"? This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              context.read<AccountsBloc>().add(DeleteAccount(account.id));
            },
            style: TextButton.styleFrom(foregroundColor: AppTheme.error),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}

// ==================== CATEGORIES SECTION ====================
class _CategoriesSection extends StatelessWidget {
  final List<Category> categories;
  final bool isLoading;
  final String error;

  const _CategoriesSection({
    required this.categories,
    required this.isLoading,
    required this.error,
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
              'Categories',
              style: GoogleFonts.manrope(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            InkWell(
              onTap: () async {
                final refreshed = await context.pushNamed(
                  AddCategoryPage.routeName,
                );
                if (refreshed == true) _refreshParent(context);
              },
              child: Text(
                'Add Category',
                style: GoogleFonts.inter(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.primary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (isLoading)
          const Center(child: CircularProgressIndicator())
        else if (error.isNotEmpty)
          Text(error)
        else if (categories.isEmpty)
          const Text('No categories yet. Add one.')
        else
          Column(
            children: categories
                .map((cat) => _CategoryItem(category: cat))
                .toList(),
          ),
      ],
    );
  }

  void _refreshParent(BuildContext context) {
    final userId = (context.read<AuthBloc>().state as AuthSuccess).user.id
        .toString();
    context.read<ProfileBloc>().add(LoadProfileData(userId));
  }
}

class _CategoryItem extends StatelessWidget {
  final Category category;

  const _CategoryItem({required this.category});

  @override
  Widget build(BuildContext context) {
    final isGlobal = category.userId == null;
    return EditCategoryItem(
      icon: DynamicIcons.getIconFromName(
        category.icon,
        color: Color(category.color.toColor),
      ),
      onEdit: isGlobal ? null : () => _editCategory(context),
      onDelete: isGlobal ? null : () => _confirmDelete(context),
      label: category.name,
      iconBgColor: Color(category.color.toColor).withOpacity(0.2),
      type: category.type == 'income' ? 'Income' : 'Expense',
    );
  }

  void _editCategory(BuildContext context) async {
    final refreshed = await context.pushNamed(
      AddCategoryPage.routeName,
      extra: category,
    );
    if (refreshed == true) _refreshParent(context);
  }

  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Category'),
        content: Text('Delete "${category.name}"? This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              context.read<CategoriesBloc>().add(DeleteCategory(category.id));
            },
            style: TextButton.styleFrom(foregroundColor: AppTheme.error),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _refreshParent(BuildContext context) {
    final userId = (context.read<AuthBloc>().state as AuthSuccess).user.id
        .toString();
    context.read<ProfileBloc>().add(LoadProfileData(userId));
  }
}

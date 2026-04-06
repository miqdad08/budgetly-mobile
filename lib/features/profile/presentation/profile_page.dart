import 'package:budgetly/common_widgets/custom_app_bar.dart';
import 'package:budgetly/common_widgets/custom_button.dart';
import 'package:budgetly/core/helpers/helpers.dart';
import 'package:budgetly/features/auth/presentation/login_page.dart';
import 'package:budgetly/features/finance/domain/account.dart';
import 'package:budgetly/features/finance/domain/category.dart';
import 'package:budgetly/features/profile/presentation/widgets/account_card.dart';
import 'package:budgetly/features/profile/presentation/widgets/category_item.dart';
import 'package:dynamic_icons/dynamic_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/theme/theme.dart';
import '../../auth/presentation/bloc/auth_bloc.dart';
import 'bloc/profile_bloc/profile_bloc.dart';

class ProfilePage extends StatefulWidget {
  final Function? onEdit;

  const ProfilePage({super.key, this.onEdit});

  @override
  State<ProfilePage> createState() => ProfilePageState();
}

class ProfilePageState extends State<ProfilePage> {
  void refresh() {
    final userId = (context.read<AuthBloc>().state as AuthSuccess).user.id;
    context.read<ProfileBloc>().add(LoadProfileData(userId.toString()));
  }

  @override
  void initState() {
    super.initState();
    refresh();
  }

  @override
  Widget build(BuildContext context) {
    final user = (context.read<AuthBloc>().state as AuthSuccess).user;
    return Scaffold(
      appBar: CustomAppBar(title: "Budgetly"),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 20),
              _ProfileHeader(name: user.name, email: user.email),
              SizedBox(height: 30),
              BlocBuilder<ProfileBloc, ProfileState>(
                builder: (context, state) {
                  return Column(
                    children: [
                      AccountsSection(
                        onManage: widget.onEdit,
                        accounts: state is ProfileLoaded ? state.accounts : [],
                        isLoading: state is ProfileLoading,
                        errorMessage: state is ProfileError
                            ? state.message
                            : '',
                      ),
                      SizedBox(height: 30),
                      CategoriesSection(
                        onEdit: widget.onEdit,
                        categories: state is ProfileLoaded
                            ? state.categories
                            : [],
                        isLoading: state is ProfileLoading,
                        errorMessage: state is ProfileError
                            ? state.message
                            : '',
                      ),
                    ],
                  );
                },
              ),
              SizedBox(height: 30),
              _ExportSection(),
              SizedBox(height: 30),
              _SecuritySection(),
              SizedBox(height: 30),
              Text(
                'Logout',
                style: GoogleFonts.manrope(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF2D3433),
                ),
              ),
              const SizedBox(height: 16),
              BlocConsumer<AuthBloc, AuthState>(
                listener: (context, state) {
                  if(state is AuthInitial) {
                    context.pushReplacementNamed(LoginPage.routeName);
                  }
                },
                builder: (context, state) {
                  return CustomButton(
                    isLoading: state is AuthLoading,
                    onPressed: () {
                      context.read<AuthBloc>().add(AuthLogout());
                    },
                    text: "Logout",
                    prefixIcon: Icons.logout,
                    backgroundColor: AppTheme.error,
                    textColor: Colors.white,
                  );
                },
              ),
              SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  final String name;
  final String email;

  const _ProfileHeader({required this.name, required this.email});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        children: [
          const SizedBox(height: 16),
          Text(
            name,
            style: GoogleFonts.manrope(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF2D3433),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            email,
            style: GoogleFonts.inter(
              fontSize: 14,
              color: const Color(0xFF596060),
            ),
          ),
        ],
      ),
    );
  }
}

class AccountsSection extends StatelessWidget {
  final List<Account> accounts;
  final Function? onManage;
  final Function(Account)? onEdit;
  final Function(Account)? onDelete;
  final bool isLoading;
  final bool isEdit;
  final String errorMessage;

  const AccountsSection({
    super.key,
    required this.accounts,
    required this.isLoading,
    required this.errorMessage,
    this.isEdit = false,
    this.onManage,
    this.onEdit,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 205,
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Accounts',
                style: GoogleFonts.manrope(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF2D3433),
                ),
              ),
              InkWell(
                onTap: () => onManage?.call(),
                child: Text(
                  isEdit ? 'Add Account' : 'Manage Accounts',
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                    color: const Color(0xFF2D6A4F),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (isLoading) ...[
            Center(child: CircularProgressIndicator()),
          ] else if (errorMessage.isNotEmpty) ...[
            Text(errorMessage, style: GoogleFonts.inter()),
          ] else ...[
            SizedBox(
              height: 160,
              child: ListView(
                scrollDirection: Axis.horizontal,
                clipBehavior: Clip.none,
                children: accounts.map((data) {
                  return AccountCard(
                    account: data,
                    isEdit: isEdit,
                    onDelete: () => onDelete?.call(data),
                    onEdit: () => onEdit?.call(data),
                  );
                }).toList(),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class CategoriesSection extends StatelessWidget {
  final Function? onEdit;
  final bool isLoading;
  final String errorMessage;
  final List<Category> categories;

  const CategoriesSection({
    super.key,
    required this.categories,
    required this.isLoading,
    required this.errorMessage,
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
              'Categories',
              style: GoogleFonts.manrope(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF2D3433),
              ),
            ),
            InkWell(
              onTap: () => onEdit?.call(),
              child: Text(
                'Manage Categories',
                style: GoogleFonts.inter(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                  color: const Color(0xFF2D6A4F),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (isLoading) ...[
          Center(child: CircularProgressIndicator()),
        ] else if (errorMessage.isNotEmpty) ...[
          Text(errorMessage, style: GoogleFonts.inter()),
        ] else ...[
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 3,
            children: categories.map((category) {
              return CategoryItem(
                icon: DynamicIcons.getIconFromName(
                  category.icon,
                  color: Color(category.color.toColor),
                ),
                label: category.name,
                iconBgColor: Color(category.color.toColor).withOpacity(0.2),
              );
            }).toList(),
          ),
        ],
      ],
    );
  }
}

class _ExportSection extends StatelessWidget {
  const _ExportSection();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFFB1F0CE).withOpacity(0.3),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF2D6A4F).withOpacity(0.1)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Financial Reports',
                    style: GoogleFonts.manrope(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF1D5C42),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Export your monthly data to CSV or Excel\nformats.',
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      color: const Color(0xFF1D5C42).withOpacity(0.8),
                    ),
                  ),
                ],
              ),
              const Icon(Icons.analytics, color: Color(0xFF2D6A4F), size: 32),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.download, size: 16),
              label: const Text('Export Excel'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2D6A4F),
                foregroundColor: const Color(0xFFE6FFEE),
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(40),
                ),
                elevation: 8,
                shadowColor: const Color(0xFF2D6A4F).withOpacity(0.2),
                textStyle: GoogleFonts.inter(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SecuritySection extends StatefulWidget {
  const _SecuritySection();

  @override
  State<_SecuritySection> createState() => _SecuritySectionState();
}

class _SecuritySectionState extends State<_SecuritySection> {
  bool _isTwoFactorEnabled = true;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Security',
          style: GoogleFonts.manrope(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: const Color(0xFF2D3433),
          ),
        ),
        const SizedBox(height: 16),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 24,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: ListTile(
            leading: const Icon(Icons.lock, color: Color(0xFF596060)),
            title: const Text(
              'Two-Factor Auth',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
            ),
            subtitle: const Text(
              'Secure your account access',
              style: TextStyle(fontSize: 10, color: Color(0xFF596060)),
            ),
            trailing: Switch(
              value: _isTwoFactorEnabled,
              onChanged: (value) {
                setState(() {
                  _isTwoFactorEnabled = value;
                });
              },
              activeColor: const Color(0xFF2D6A4F),
            ),
          ),
        ),
      ],
    );
  }
}

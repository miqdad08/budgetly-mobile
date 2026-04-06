import 'package:budgetly/features/main_nav/widgets/nav_item.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import '../finance/presentation/add_transaction_page.dart';
import '../finance/presentation/home_page.dart';
import '../finance/presentation/transactions_page.dart';
import '../profile/presentation/manage_accounts_page.dart';
import '../profile/presentation/profile_page.dart';

class MainPage extends StatefulWidget {
  final int? pageIndex;
  static const routeName = "main-page";

  const MainPage({super.key, this.pageIndex});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int _currentIndex = 0;

  final _homeKey = GlobalKey<HomePageState>();
  final _transactionsKey = GlobalKey<TransactionsPageState>();
  final _profileKey = GlobalKey<ProfilePageState>();

  late final List<Widget> _pages = [
    HomePage(key: _homeKey, onEdit: () => navigateTo(1)),
    TransactionsPage(key: _transactionsKey),
    const SizedBox.shrink(),
    ManageAccountsPage(),
    ProfilePage(key: _profileKey, onEdit: () => navigateTo(3)),
  ];

  void navigateTo(int index) => setState(() => _currentIndex = index);

  @override
  void initState() {
    super.initState();
    if (widget.pageIndex != null) {
      _currentIndex = widget.pageIndex!;
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) async {
        if (didPop) return;
        final shouldExit = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Exit App'),
            content: const Text('Are you sure you want to exit?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('No'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Yes'),
              ),
            ],
          ),
        );
        if (shouldExit == true) {
          SystemNavigator.pop();
        }
      },
      child: Scaffold(
        body: IndexedStack(index: _currentIndex, children: _pages),
        bottomNavigationBar: BottomNavBar(
          currentIndex: _currentIndex,
          onTap: (i) async {
            if (i == 2) {
              final result = await context.push<bool>(
                "/${AddTransactionPage.routeName}",
              );
              if (result == true) {
                _homeKey.currentState?.refresh();
                _transactionsKey.currentState?.refresh();
                // _profileKey.currentState?.refresh();
              }
            } else {
              navigateTo(i);
            }
          },
        ),
      ),
    );
  }
}

class BottomNavBar extends StatelessWidget {
  const BottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;
  static const _items = <_NavItem>[
    _NavItem(icon: Icons.home_rounded, label: 'Home'),
    _NavItem(icon: Icons.receipt_long, label: 'Transactions'),
    _NavItem(icon: Icons.add_circle_outline, label: 'Add Transactions'),
    _NavItem(icon: Icons.account_balance_wallet_outlined, label: 'Accounts'),
    _NavItem(icon: Icons.person_2_outlined, label: 'Profile'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 100,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.8),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(40)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(_items.length, (index) {
          final item = _items[index];
          final isActive = index == currentIndex;
          return NavItem(
            icon: item.icon,
            isActive: isActive,
            onTap: () => onTap(index),
          );
        }),
      ),
    );
  }
}

class _NavItem {
  const _NavItem({required this.icon, required this.label});

  final IconData icon;
  final String label;
}

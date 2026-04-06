import 'package:budgetly/features/auth/presentation/login_page.dart';
import 'package:budgetly/features/auth/presentation/register_page.dart';
import 'package:budgetly/features/auth/presentation/splash_page.dart';
import 'package:budgetly/features/finance/domain/account.dart';
import 'package:budgetly/features/finance/domain/category.dart';
import 'package:budgetly/features/finance/domain/transaction.dart';
import 'package:budgetly/features/finance/presentation/add_transaction_page.dart';
import 'package:budgetly/features/main_nav/main_nav.dart';
import 'package:budgetly/features/profile/presentation/add_account_page.dart';
import 'package:budgetly/features/profile/presentation/add_category_page.dart';
import 'package:go_router/go_router.dart';

import 'features/finance/presentation/home_page.dart';
import 'features/finance/presentation/transaction_detail_page.dart';

final router = GoRouter(
  initialLocation: '/${SplashPage.routeName}',
  routes: [
    GoRoute(
      path: "/${SplashPage.routeName}",
      name: SplashPage.routeName,
      builder: (context, state) => const SplashPage(),
    ),
    GoRoute(
      path: "/${LoginPage.routeName}",
      name: LoginPage.routeName,
      builder: (context, state) => const LoginPage(),
    ),
    GoRoute(
      path: "/${RegisterPage.routeName}",
      name: RegisterPage.routeName,
      builder: (context, state) => const RegisterPage(),
    ),
    GoRoute(
      path: "/${MainPage.routeName}",
      name: MainPage.routeName,
      builder: (context, state) => MainPage(pageIndex: state.extra as int?),
    ),
    GoRoute(
      path: "/${HomePage.routeName}",
      name: HomePage.routeName,
      builder: (context, state) => const HomePage(),
    ),
    GoRoute(
      path: "/${AddTransactionPage.routeName}",
      name: AddTransactionPage.routeName,
      builder: (context, state) =>
          AddTransactionPage(transaction: state.extra as Transaction?),
    ),
    GoRoute(
      path: "/${TransactionDetailsPage.routeName}",
      name: TransactionDetailsPage.routeName,
      builder: (context, state) =>
          TransactionDetailsPage(transaction: state.extra as Transaction),
    ),
    GoRoute(
      path: "/${AddAccountPage.routeName}",
      name: AddAccountPage.routeName,
      builder: (context, state) =>
          AddAccountPage(account: state.extra as Account?),
    ),
    GoRoute(
      path: "/${AddCategoryPage.routeName}",
      name: AddCategoryPage.routeName,
      builder: (context, state) =>
          AddCategoryPage(category: state.extra as Category?),
    ),
  ],
);

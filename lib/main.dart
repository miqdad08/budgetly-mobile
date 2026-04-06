import 'package:budgetly/features/finance/presentation/bloc/add_transaction_bloc/add_transaction_bloc.dart';
import 'package:budgetly/features/finance/presentation/bloc/home_bloc/home_bloc.dart';
import 'package:budgetly/features/finance/presentation/bloc/transactions_bloc/transactions_bloc.dart';
import 'package:budgetly/features/profile/presentation/bloc/accounts_bloc/accounts_bloc.dart';
import 'package:budgetly/features/profile/presentation/bloc/categories_bloc/categories_bloc.dart';
import 'package:budgetly/features/profile/presentation/bloc/profile_bloc/profile_bloc.dart';
import 'package:budgetly/router.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/theme/theme.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'injection.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
    url: 'https://svbenagibqlwukrnxrqu.supabase.co',
    anonKey:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InN2YmVuYWdpYnFsd3Vrcm54cnF1Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzQ5NzExMjgsImV4cCI6MjA5MDU0NzEyOH0.nv2lGgIgc5aTijl9oqyaM-EOd5aMK71wASApHAm2lnk', // ganti dengan anon key
  );
  await init(); // init get_it

  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>(
          create: (context) => AuthBloc()..add(GetCurrentUser()),
        ),
        BlocProvider<HomeBloc>(create: (context) => HomeBloc()),
        BlocProvider<TransactionsBloc>(create: (context) => TransactionsBloc()),
        BlocProvider<ProfileBloc>(create: (context) => ProfileBloc()),
        BlocProvider<AddTransactionBloc>(
          create: (context) => AddTransactionBloc(),
        ),
        BlocProvider<CategoriesBloc>(create: (context) => CategoriesBloc()),
        BlocProvider<AccountsBloc>(create: (context) => AccountsBloc()),
      ],
      child: MaterialApp.router(
        title: 'Financial Tracker',
        theme: AppTheme.lightTheme,
        debugShowCheckedModeBanner: false,
        routeInformationParser: router.routeInformationParser,
        routerDelegate: router.routerDelegate,
        routeInformationProvider: router.routeInformationProvider,
      ),
    );
  }
}

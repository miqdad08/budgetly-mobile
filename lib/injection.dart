import 'package:budgetly/features/profile/data/profile_repository.dart';
import 'package:get_it/get_it.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'features/auth/data/auth_repository.dart';
import 'features/finance/data/finance_repository.dart';

final getIt = GetIt.instance;

Future<void> init() async {
  getIt.registerLazySingleton<SupabaseClient>(() => Supabase.instance.client);

  // Repository
  getIt.registerLazySingleton<AuthRepository>(
    () => AuthRepository(supabaseClient: getIt<SupabaseClient>()),
  );

  getIt.registerLazySingleton<FinanceRepository>(
    () => FinanceRepository(supabaseClient: getIt()),
  );

  getIt.registerLazySingleton<ProfileRepository>(
    () => ProfileRepository(supabaseClient: getIt()),
  );
}

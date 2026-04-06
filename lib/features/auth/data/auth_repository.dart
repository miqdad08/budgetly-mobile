import 'package:budgetly/features/auth/domain/user.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:fpdart/fpdart.dart';
import '../domain/auth_failure.dart';

class AuthRepository {
  final SupabaseClient _supabaseClient;

  AuthRepository({required SupabaseClient supabaseClient})
    : _supabaseClient = supabaseClient;

  Future<Either<AuthFailure, UserModel>> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _supabaseClient.auth.signInWithPassword(
        email: email,
        password: password,
      );

      final session = response.session;
      if (session == null) {
        return Left(InvalidEmailOrPassword());
      }

      final userData = await _supabaseClient
          .from('users')
          .select()
          .eq('email', email)
          .maybeSingle();

      print("ceki $userData");

      if (userData == null) {
        return Left(ServerFailure('User data not found'));
      }

      final user = UserModel(
        id: userData['id'],
        name: userData['name'],
        email: userData['email'],
        authUserId: session.user.id,
      );

      return Right(user);
    } on AuthException catch (e) {
      if (e.message.contains('Invalid login credentials')) {
        return Left(InvalidEmailOrPassword());
      }
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  Future<Either<AuthFailure, UserModel>> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final response = await _supabaseClient.auth.signUp(
        email: email,
        password: password,
      );

      // Get user ID from either session (if auto-login) or from the user object
      final userId = response.session?.user.id ?? response.user?.id;
      if (userId == null) {
        return Left(ServerFailure('Sign up failed: No user ID returned'));
      }

      // Insert into custom users table
      final newUser = {
        'name': name,
        'email': email,
        'auth_user_id': userId,
        'created_at': DateTime.now().toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      };

      final inserted = await _supabaseClient
          .from('users')
          .insert(newUser)
          .select()
          .single();

      final user = UserModel(
        id: inserted['id'],
        name: inserted['name'],
        email: inserted['email'],
        authUserId: inserted['auth_user_id'],
      );

      return Right(user);
    } on AuthException catch (e) {
      if (e.message.contains('User already registered')) {
        return Left(EmailAlreadyInUse());
      }
      if (e.message.contains('Password should be at least 6 characters')) {
        return Left(WeakPassword());
      }
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  Future<Either<AuthFailure, void>> signOut() async {
    try {
      await _supabaseClient.auth.signOut();
      return Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  Future<Either<AuthFailure, UserModel?>> getCurrentUser() async {
    try {
      final session = _supabaseClient.auth.currentSession;
      if (session == null) return right(null);

      final userData = await _supabaseClient
          .from('users')
          .select()
          .eq('email', session.user.email!)
          .maybeSingle();

      if (userData == null) return right(null);

      final user = UserModel(
        id: userData['id'],
        name: userData['name'],
        email: userData['email'],
        authUserId: session.user.id,
      );

      return Right(user);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}

import 'package:fpdart/fpdart.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../auth/domain/auth_failure.dart';
import '../../finance/domain/account.dart';
import '../../finance/domain/category.dart';

class ProfileRepository {
  final SupabaseClient _supabaseClient;

  ProfileRepository({required SupabaseClient supabaseClient})
    : _supabaseClient = supabaseClient;

  Future<Either<ServerFailure, List<Account>>> getUserAccounts(
    String userId,
  ) async {
    try {
      final response = await _supabaseClient
          .from('accounts')
          .select()
          .eq('user_id', userId)
          .isFilter('deleted_at', null)
          .order('name');

      final accounts = response.map((json) => Account.fromJson(json)).toList();
      return Right(accounts);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  Future<Either<ServerFailure, List<Category>>> getUserCategories(
    String userId, {
    String? categoryType,
  }) async {
    try {
      var query = _supabaseClient
          .from('categories')
          .select()
          .or('user_id.eq.$userId,user_id.is.null')
          .isFilter('deleted_at', null);

      if (categoryType != null) {
        query = query.eq('type', categoryType);
      }

      final response = await query.order('name');
      final categories = response
          .map((json) => Category.fromJson(json))
          .toList();
      return Right(categories);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  Future<Either<ServerFailure, void>> addAccount({
    required String userId,
    required String name,
    required String type,
    double balance = 0,
  }) async {
    try {
      await _supabaseClient.from('accounts').insert({
        'user_id': int.parse(userId),
        'name': name,
        'type': type,
        'balance': balance,
        'created_at': DateTime.now().toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      });
      return Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  Future<Either<ServerFailure, void>> updateAccount({
    required int accountId,
    required String name,
    required String type,
    required double balance,
  }) async {
    try {
      await _supabaseClient
          .from('accounts')
          .update({
            'name': name,
            'type': type,
            'balance': balance,
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('id', accountId);
      return Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  Future<Either<ServerFailure, void>> deleteAccount(int accountId) async {
    try {
      // Check if account has any transactions
      final txCheck = await _supabaseClient
          .from('transactions')
          .select('id')
          .eq('account_id', accountId)
          .limit(1);
      if (txCheck.isNotEmpty) {
        return Left(
          ServerFailure('Cannot delete account with existing transactions'),
        );
      }
      // Soft delete
      await _supabaseClient
          .from('accounts')
          .update({'deleted_at': DateTime.now().toIso8601String()})
          .eq('id', accountId);
      return Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  // ============ CATEGORY MANAGEMENT ============

  Future<Either<ServerFailure, void>> addCategory({
    required String userId,
    required String name,
    required String type,
    String icon = 'category',
    String color = 'slate',
  }) async {
    try {
      await _supabaseClient.from('categories').insert({
        'user_id': int.parse(userId),
        'name': name,
        'type': type,
        'icon': icon,
        'color': color,
        'created_at': DateTime.now().toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      });
      return Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  Future<Either<ServerFailure, void>> updateCategory({
    required int categoryId,
    required String name,
    required String type,
    required String icon,
    required String color,
  }) async {
    try {
      await _supabaseClient
          .from('categories')
          .update({
            'name': name,
            'type': type,
            'icon': icon,
            'color': color,
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('id', categoryId);
      return Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  Future<Either<ServerFailure, void>> deleteCategory(int categoryId) async {
    try {
      final txCheck = await _supabaseClient
          .from('transactions')
          .select('id')
          .eq('category_id', categoryId)
          .limit(1);
      if (txCheck.isNotEmpty) {
        return Left(
          ServerFailure('Cannot delete category with existing transactions'),
        );
      }
      // Soft delete
      await _supabaseClient
          .from('categories')
          .update({'deleted_at': DateTime.now().toIso8601String()})
          .eq('id', categoryId);
      return Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}

import 'package:logger/logger.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:fpdart/fpdart.dart';

import '../../auth/domain/auth_failure.dart';
import '../domain/category.dart';
import '../domain/home_stats.dart';
import '../domain/transaction.dart';
import '../domain/transaction_param.dart';

class FinanceRepository {
  final SupabaseClient _supabaseClient;

  FinanceRepository({required SupabaseClient supabaseClient})
    : _supabaseClient = supabaseClient;

  Future<Either<ServerFailure, HomeStats>> getHomeStats(String userId) async {
    try {
      // 1. Total balance
      final accountsResponse = await _supabaseClient
          .from('accounts')
          .select('balance')
          .eq('user_id', userId)
          .isFilter('deleted_at', null);

      final totalBalance = accountsResponse.fold<double>(
        0,
        (sum, acc) => sum + (acc['balance'] as num).toDouble(),
      );

      // 2. Monthly income & expense
      final now = DateTime.now();
      final startOfMonth = DateTime(now.year, now.month, 1);
      final endOfMonth = DateTime(now.year, now.month + 1, 0);
      final startStr = startOfMonth.toIso8601String().split('T')[0];
      final endStr = endOfMonth.toIso8601String().split('T')[0];

      final transactionsResponse = await _supabaseClient
          .from('transactions')
          .select('type, amount')
          .eq('user_id', userId)
          .gte('date', startStr)
          .lte('date', endStr)
          .isFilter('deleted_at', null);

      double monthlyIncome = 0;
      double monthlyExpense = 0;
      print("Transactions for month: $transactionsResponse");
      for (var tx in transactionsResponse) {
        if (tx['type'] == 'income') {
          monthlyIncome += (tx['amount'] as num).toDouble();
        } else {
          monthlyExpense += (tx['amount'] as num).toDouble();
        }
      }

      // 3. Spending trend last 7 days (expenses)
      final last7Days = List.generate(7, (i) {
        final date = now.subtract(Duration(days: i));
        return date.toIso8601String().split('T')[0];
      }).reversed.toList(); // from oldest to newest

      final trendResponse = await _supabaseClient
          .from('transactions')
          .select('date, amount')
          .eq('user_id', userId)
          .eq('type', 'expense')
          .gte('date', last7Days.first)
          .lte('date', last7Days.last)
          .isFilter('deleted_at', null);

      final Map<String, double> dailySum = {};
      for (var tx in trendResponse) {
        final day = tx['date'];
        dailySum[day] = (dailySum[day] ?? 0) + (tx['amount'] as num).toDouble();
      }
      final spendingTrend = last7Days.map((day) => dailySum[day] ?? 0).toList();

      // 4. Recent transactions (last 3)
      final recentResponse = await _supabaseClient
          .from('transactions')
          .select('*, categories(name, icon, color), accounts(name)')
          .eq('user_id', userId)
          .isFilter('deleted_at', null)
          .order('created_at', ascending: false)
          .limit(3);
      final recentTransactions = recentResponse
          .map((json) => Transaction.fromJson(json))
          .toList();

      final stats = HomeStats(
        totalBalance: totalBalance,
        monthlyIncome: monthlyIncome,
        monthlyExpense: monthlyExpense,
        spendingTrend: spendingTrend,
        recentTransactions: recentTransactions,
      );

      return Right(stats);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  Future<Either<ServerFailure, List<Transaction>>> getTransactions({
    required String userId,
    DateTime? month,
    int? categoryId,
    String? search,
  }) async {
    try {
      // Build query with filters only (no order yet)
      var query = _supabaseClient
          .from('transactions')
          .select('*, categories(name, icon, color), accounts(name)')
          .eq('user_id', userId)
          .isFilter('deleted_at', null);

      if (month != null) {
        final start = DateTime(month.year, month.month, 1);
        final end = DateTime(month.year, month.month + 1, 0);
        final startStr = start.toIso8601String().split('T')[0];
        final endStr = end.toIso8601String().split('T')[0];
        query = query.gte('date', startStr).lt('date', endStr);
      }

      if (categoryId != null) {
        query = query.eq('category_id', categoryId);
      }

      if (search != null && search.isNotEmpty) {
        query = query.ilike('notes', '%$search%');
      }

      // Apply order after all filters, then execute
      final response = await query.order('date', ascending: false);

      final transactions = response
          .map((json) => Transaction.fromJson(json))
          .toList();
      return Right(transactions);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  Future<Either<ServerFailure, List<Category>>> getCategories(
    String userId,
  ) async {
    try {
      final response = await _supabaseClient
          .from('categories')
          .select()
          .or('user_id.eq.$userId,user_id.is.null')
          .isFilter('deleted_at', null)
          .order('name');
      final categories = response
          .map((json) => Category.fromJson(json))
          .toList();
      return Right(categories);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  // Di FinanceRepository
  Future<Either<ServerFailure, List<DateTime>>> getUserMonths(
    String userId,
  ) async {
    try {
      final response = await _supabaseClient
          .from('transactions')
          .select('date')
          .eq('user_id', userId)
          .isFilter('deleted_at', null)
          .order('date', ascending: false);

      final months = <DateTime>{};
      for (var tx in response) {
        final date = DateTime.parse(tx['date']);
        months.add(DateTime(date.year, date.month, 1));
      }
      final sorted = months.toList()..sort((a, b) => b.compareTo(a));
      return Right(sorted);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  Future<Either<ServerFailure, void>> addTransaction(TransactionParams params) async {
    try {
      await _supabaseClient.rpc('add_transaction_with_balance', params: {
        'p_user_id': int.parse(params.userId),
        'p_type': params.type,
        'p_amount': params.amount,
        'p_category_id': params.categoryId,
        'p_account_id': params.accountId,
        'p_date': params.date.toIso8601String().split('T')[0],
        'p_notes': params.notes,
      });
      return Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  Future<Either<ServerFailure, void>> updateTransaction(TransactionParams params) async {
    try {
      if (params.editId == null) return Left(ServerFailure('No transaction ID'));
      await _supabaseClient.rpc('update_transaction_with_balance', params: {
        'p_transaction_id': params.editId,
        'p_user_id': int.parse(params.userId),
        'p_type': params.type,
        'p_amount': params.amount,
        'p_category_id': params.categoryId,
        'p_account_id': params.accountId,
        'p_date': params.date.toIso8601String().split('T')[0],
        'p_notes': params.notes,
      });
      return Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  Future<Either<ServerFailure, void>> deleteTransaction(int transactionId, int userId) async {
    try {
      await _supabaseClient.rpc('delete_transaction_with_balance', params: {
        'p_transaction_id': transactionId,
        'p_user_id': userId,
      });
      return Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}

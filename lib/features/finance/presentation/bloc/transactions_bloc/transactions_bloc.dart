import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';

import '../../../../../injection.dart';
import '../../../data/finance_repository.dart';
import '../../../domain/category.dart';
import '../../../domain/transaction.dart';

part 'transactions_event.dart';

part 'transactions_state.dart';

class TransactionsBloc extends Bloc<TransactionsEvent, TransactionsState> {
  final FinanceRepository _financeRepo = getIt<FinanceRepository>();
  String? _currentUserId;
  List<Category> _cachedCategories = [];
  List<DateTime> _allMonths = []; // cache semua bulan

  TransactionsBloc() : super(TransactionsInitial()) {
    on<LoadTransactions>(_onLoad);
    on<FilterTransactions>(_onFilter);
  }

  Future<void> _onLoad(
    LoadTransactions event,
    Emitter<TransactionsState> emit,
  ) async {
    _currentUserId = event.userId;
    emit(TransactionsLoading());

    if (_allMonths.isEmpty) {
      final monthsResult = await _financeRepo.getUserMonths(event.userId);
      monthsResult.fold(
        (failure) => emit(TransactionsError(failure.message)),
        (months) => _allMonths = months,
      );
      if (state is TransactionsError) return;
    }

    if (_cachedCategories.isEmpty) {
      final categoriesResult = await _financeRepo.getCategories(event.userId);
      categoriesResult.fold(
        (failure) => emit(TransactionsError(failure.message)),
        (cats) => _cachedCategories = cats,
      );
      if (state is TransactionsError) return;
    }

    // 3. Load transaksi dengan filter
    final transactionsResult = await _financeRepo.getTransactions(
      userId: event.userId,
      month: event.month,
      categoryId: event.categoryId,
      search: event.search,
    );
    transactionsResult.fold(
      (failure) => emit(TransactionsError(failure.message)),
      (transactions) => emit(
        TransactionsLoaded(
          transactions: transactions,
          categories: _cachedCategories,
          selectedMonth: event.month,
          selectedCategoryId: event.categoryId,
          searchQuery: event.search,
          allMonths: _allMonths,
        ),
      ),
    );
  }

  Future<void> _onFilter(
    FilterTransactions event,
    Emitter<TransactionsState> emit,
  ) async {
    if (_currentUserId == null) return;
    emit(TransactionsLoading());

    final transactionsResult = await _financeRepo.getTransactions(
      userId: _currentUserId!,
      month: event.month,
      categoryId: event.categoryId,
      search: event.search,
    );
    transactionsResult.fold(
      (failure) => emit(TransactionsError(failure.message)),
      (transactions) {
        // Ambil state saat ini untuk mendapatkan categories dan allMonths
        final currentState = state;
        if (currentState is TransactionsLoaded) {
          emit(
            TransactionsLoaded(
              transactions: transactions,
              categories: currentState.categories,
              selectedMonth: event.month,
              selectedCategoryId: event.categoryId,
              searchQuery: event.search,
              allMonths: currentState.allMonths,
            ),
          );
        } else {
          emit(
            TransactionsLoaded(
              transactions: transactions,
              categories: _cachedCategories,
              selectedMonth: event.month,
              selectedCategoryId: event.categoryId,
              searchQuery: event.search,
              allMonths: _allMonths,
            ),
          );
        }
      },
    );
  }
}

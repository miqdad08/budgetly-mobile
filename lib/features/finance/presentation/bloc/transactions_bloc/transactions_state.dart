part of 'transactions_bloc.dart';

abstract class TransactionsState extends Equatable {
  const TransactionsState();

  @override
  List<Object?> get props => [];
}

class TransactionsInitial extends TransactionsState {}

class TransactionsLoading extends TransactionsState {}

class TransactionsLoaded extends TransactionsState {
  final List<Transaction> transactions;
  final List<Category> categories;
  final DateTime? selectedMonth;
  final int? selectedCategoryId;
  final String? searchQuery;
  final List<DateTime> allMonths;

  const TransactionsLoaded({
    required this.transactions,
    required this.categories,
    this.selectedMonth,
    this.selectedCategoryId,
    this.searchQuery,
    required this.allMonths,
  });

  @override
  List<Object?> get props => [
    transactions,
    categories,
    selectedMonth,
    selectedCategoryId,
    searchQuery,
    allMonths,
  ];
}

class TransactionsError extends TransactionsState {
  final String message;

  const TransactionsError(this.message);

  @override
  List<Object> get props => [message];
}

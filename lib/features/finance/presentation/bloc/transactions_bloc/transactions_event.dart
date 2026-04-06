part of 'transactions_bloc.dart';

abstract class TransactionsEvent extends Equatable {
  const TransactionsEvent();

  @override
  List<Object> get props => [];
}

class LoadTransactions extends TransactionsEvent {
  final String userId;
  final DateTime? month;
  final int? categoryId;
  final String? search;

  const LoadTransactions({
    required this.userId,
    this.month,
    this.categoryId,
    this.search,
  });

  @override
  List<Object> get props => [userId];
}

class FilterTransactions extends TransactionsEvent {
  final DateTime? month;
  final int? categoryId;
  final String? search;

  const FilterTransactions({this.month, this.categoryId, this.search});
}

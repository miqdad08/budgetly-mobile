part of 'add_transaction_bloc.dart';

abstract class AddTransactionState extends Equatable {
  const AddTransactionState();

  @override
  List<Object?> get props => [];
}

class AddTransactionInitial extends AddTransactionState {}

class AddTransactionLoading extends AddTransactionState {}

class AddTransactionSuccess extends AddTransactionState {}

class AddTransactionFailure extends AddTransactionState {
  final String message;

  const AddTransactionFailure(this.message);

  @override
  List<Object> get props => [message];
}

class LoadUserData extends AddTransactionState {
  final List<Account> accounts;
  final List<Category> categories;
  final Transaction? existingTx;

  const LoadUserData({
    required this.accounts,
    required this.categories,
    this.existingTx,
  });

  @override
  List<Object?> get props => [accounts, categories, existingTx];
}

part of 'add_transaction_bloc.dart';

abstract class AddTransactionEvent extends Equatable {
  const AddTransactionEvent();

  @override
  List<Object?> get props => [];
}

class AddTransaction extends AddTransactionEvent {
  final TransactionParams params;

  const AddTransaction({required this.params});

  @override
  List<Object?> get props => [params];
}

class GetUserData extends AddTransactionEvent {
  final String userId;
  final String categoryType;
  final Transaction? existingTx;

  const GetUserData({
    required this.userId,
    required this.categoryType,
    this.existingTx,
  });

  @override
  List<Object?> get props => [userId, categoryType, existingTx];
}

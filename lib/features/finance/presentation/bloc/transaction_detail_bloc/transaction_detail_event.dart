part of 'transaction_detail_bloc.dart';

abstract class TransactionDetailEvent extends Equatable {
  const TransactionDetailEvent();
  @override
  List<Object?> get props => [];
}

class DeleteTransaction extends TransactionDetailEvent {
  final int transactionId;
  final int userId;
  const DeleteTransaction(this.transactionId, this.userId);
}

class EditTransaction extends TransactionDetailEvent {
  final TransactionParams params;
  const EditTransaction(this.params);
}
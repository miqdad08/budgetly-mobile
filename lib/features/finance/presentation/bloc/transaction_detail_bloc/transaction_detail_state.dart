part of 'transaction_detail_bloc.dart';

abstract class TransactionDetailState extends Equatable {
  const TransactionDetailState();
  @override
  List<Object?> get props => [];
}

class TransactionDetailInitial extends TransactionDetailState {}

class TransactionDetailLoading extends TransactionDetailState {}

class TransactionDetailSuccess extends TransactionDetailState {}

class TransactionDetailFailure extends TransactionDetailState {
  final String message;
  const TransactionDetailFailure(this.message);
  @override
  List<Object> get props => [message];
}
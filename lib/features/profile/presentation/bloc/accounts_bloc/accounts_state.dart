part of 'accounts_bloc.dart';

abstract class AccountsState extends Equatable {
  const AccountsState();
  @override
  List<Object?> get props => [];
}

class AccountsInitial extends AccountsState {}

class AccountsLoading extends AccountsState {}

class AccountsLoaded extends AccountsState {
  final List<Account> accounts;
  const AccountsLoaded(this.accounts);
  @override
  List<Object> get props => [accounts];
}

class AccountsOperationSuccess extends AccountsState {}

class AccountsFailure extends AccountsState {
  final String message;
  const AccountsFailure(this.message);
  @override
  List<Object> get props => [message];
}
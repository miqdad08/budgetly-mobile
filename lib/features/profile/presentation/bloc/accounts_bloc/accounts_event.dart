part of 'accounts_bloc.dart';

abstract class AccountsEvent extends Equatable {
  const AccountsEvent();

  @override
  List<Object?> get props => [];
}

class LoadAccounts extends AccountsEvent {
  final String userId;

  const LoadAccounts(this.userId);
}

class AddAccount extends AccountsEvent {
  final String userId;
  final String name;
  final String type;
  final double balance;

  const AddAccount({
    required this.userId,
    required this.name,
    required this.type,
    this.balance = 0,
  });

  @override
  List<Object?> get props => [userId, name, type, balance];
}

class UpdateAccount extends AccountsEvent {
  final int id;
  final String name;
  final String type;
  final double balance;

  const UpdateAccount({
    required this.id,
    required this.name,
    required this.type,
    required this.balance,
  });

  @override
  List<Object?> get props => [id, name, type, balance];
}

class DeleteAccount extends AccountsEvent {
  final int id;

  const DeleteAccount(this.id);
}

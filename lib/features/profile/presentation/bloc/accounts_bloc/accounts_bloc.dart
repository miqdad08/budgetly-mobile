import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../../../injection.dart';
import '../../../../finance/domain/account.dart';
import '../../../data/profile_repository.dart';

part 'accounts_event.dart';

part 'accounts_state.dart';

class AccountsBloc extends Bloc<AccountsEvent, AccountsState> {
  final ProfileRepository _profileRepo = getIt<ProfileRepository>();

  AccountsBloc() : super(AccountsInitial()) {
    on<LoadAccounts>(_onLoadAccounts);
    on<AddAccount>(_onAddAccount);
    on<UpdateAccount>(_onUpdateAccount);
    on<DeleteAccount>(_onDeleteAccount);
  }

  Future<void> _onLoadAccounts(
    LoadAccounts event,
    Emitter<AccountsState> emit,
  ) async {
    emit(AccountsLoading());
    final result = await _profileRepo.getUserAccounts(event.userId);
    result.fold(
      (failure) => emit(AccountsFailure(failure.message)),
      (accounts) => emit(AccountsLoaded(accounts)),
    );
  }

  Future<void> _onAddAccount(
    AddAccount event,
    Emitter<AccountsState> emit,
  ) async {
    emit(AccountsLoading());
    final result = await _profileRepo.addAccount(
      userId: event.userId,

      name: event.name,
      type: event.type,
      balance: event.balance,
    );
    result.fold(
      (failure) => emit(AccountsFailure(failure.message)),
      (_) => emit(AccountsOperationSuccess()),
    );
  }

  Future<void> _onUpdateAccount(
    UpdateAccount event,
    Emitter<AccountsState> emit,
  ) async {
    emit(AccountsLoading());
    final result = await _profileRepo.updateAccount(
      accountId: event.id,
      name: event.name,
      type: event.type,
      balance: event.balance,
    );
    result.fold(
      (failure) => emit(AccountsFailure(failure.message)),
      (_) => emit(AccountsOperationSuccess()),
    );
  }

  Future<void> _onDeleteAccount(
    DeleteAccount event,
    Emitter<AccountsState> emit,
  ) async {
    emit(AccountsLoading());
    final result = await _profileRepo.deleteAccount(event.id);
    result.fold(
      (failure) => emit(AccountsFailure(failure.message)),
      (_) => emit(AccountsOperationSuccess()),
    );
  }
}

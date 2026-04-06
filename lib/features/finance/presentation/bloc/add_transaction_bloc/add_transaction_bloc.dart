import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../../../injection.dart';
import '../../../data/finance_repository.dart';
import '../../../domain/account.dart';
import '../../../domain/category.dart';
import '../../../domain/transaction.dart';
import '../../../domain/transaction_param.dart';
import '../../../../profile/data/profile_repository.dart';

part 'add_transaction_event.dart';

part 'add_transaction_state.dart';

class AddTransactionBloc
    extends Bloc<AddTransactionEvent, AddTransactionState> {
  final FinanceRepository _financeRepo = getIt<FinanceRepository>();
  final ProfileRepository _profileRepo = getIt<ProfileRepository>();

  AddTransactionBloc() : super(AddTransactionInitial()) {
    on<AddTransaction>(_onAddTransaction);
    on<GetUserData>(_onGetUserData);
  }

  Future<void> _onAddTransaction(
    AddTransaction event,
    Emitter<AddTransactionState> emit,
  ) async {
    emit(AddTransactionLoading());
    final result = event.params.editId != null
        ? await _financeRepo.updateTransaction(event.params)
        : await _financeRepo.addTransaction(event.params);
    result.fold(
      (failure) => emit(AddTransactionFailure(failure.message)),
      (_) => emit(AddTransactionSuccess()),
    );
  }

  Future<void> _onGetUserData(
    GetUserData event,
    Emitter<AddTransactionState> emit,
  ) async {
    emit(AddTransactionLoading());
    final accountsResult = await _profileRepo.getUserAccounts(event.userId);
    final categoriesResult = await _profileRepo.getUserCategories(
      event.userId,
      categoryType: event.categoryType,
    );

    List<Account> accounts = [];
    List<Category> categories = [];

    bool hasError = false;
    String errorMessage = '';

    accountsResult.fold((failure) {
      hasError = true;
      errorMessage = failure.message;
    }, (acc) => accounts = acc);
    if (!hasError) {
      categoriesResult.fold((failure) {
        hasError = true;
        errorMessage = failure.message;
      }, (cats) => categories = cats);
    }

    if (hasError) {
      emit(AddTransactionFailure(errorMessage));
    } else {
      emit(
        LoadUserData(
          accounts: accounts,
          categories: categories,
          existingTx: event.existingTx,
        ),
      );
    }
  }
}

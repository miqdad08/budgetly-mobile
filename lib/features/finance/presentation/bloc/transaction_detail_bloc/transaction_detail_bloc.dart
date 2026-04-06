import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../../../injection.dart';
import '../../../data/finance_repository.dart';
import '../../../domain/transaction_param.dart';

part 'transaction_detail_event.dart';

part 'transaction_detail_state.dart';

class TransactionDetailBloc
    extends Bloc<TransactionDetailEvent, TransactionDetailState> {
  final FinanceRepository _financeRepo = getIt<FinanceRepository>();

  TransactionDetailBloc() : super(TransactionDetailInitial()) {
    on<DeleteTransaction>(_onDelete);
    on<EditTransaction>(_onEdit);
  }

  Future<void> _onDelete(
    DeleteTransaction event,
    Emitter<TransactionDetailState> emit,
  ) async {
    emit(TransactionDetailLoading());
    final result = await _financeRepo.deleteTransaction(
      event.transactionId,
      event.userId,
    );
    result.fold(
      (failure) => emit(TransactionDetailFailure(failure.message)),
      (_) => emit(TransactionDetailSuccess()),
    );
  }

  Future<void> _onEdit(
    EditTransaction event,
    Emitter<TransactionDetailState> emit,
  ) async {
    emit(TransactionDetailLoading());
    final result = await _financeRepo.updateTransaction(event.params);
    result.fold(
      (failure) => emit(TransactionDetailFailure(failure.message)),
      (_) => emit(TransactionDetailSuccess()),
    );
  }
}

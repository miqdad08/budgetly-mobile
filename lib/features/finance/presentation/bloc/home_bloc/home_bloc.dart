import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';

import '../../../../../injection.dart';
import '../../../data/finance_repository.dart';
import '../../../domain/home_stats.dart';

part 'home_event.dart';

part 'home_state.dart';

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  final FinanceRepository _financeRepo = getIt<FinanceRepository>();

  HomeBloc() : super(HomeInitial()) {
    on<LoadHomeStats>(_onLoad);
    on<RefreshHomeStats>(_onRefresh);
  }

  Future<void> _onLoad(LoadHomeStats event, Emitter<HomeState> emit) async {
    emit(HomeLoading());
    final result = await _financeRepo.getHomeStats(event.userId);
    result.fold(
      (failure) => emit(HomeError(failure.message)),
      (stats) => emit(HomeLoaded(stats)),
    );
  }

  Future<void> _onRefresh(
    RefreshHomeStats event,
    Emitter<HomeState> emit,
  ) async {
    emit(HomeLoading());
    final result = await _financeRepo.getHomeStats(event.userId);
    result.fold(
      (failure) => emit(HomeError(failure.message)),
      (stats) => emit(HomeLoaded(stats)),
    );
  }
}

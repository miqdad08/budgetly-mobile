import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../injection.dart';
import '../../data/auth_repository.dart';
import '../../domain/auth_failure.dart';
import '../../domain/auth_params.dart';
import '../../domain/user.dart';

part 'auth_event.dart';

part 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository _authRepository = getIt<AuthRepository>();

  AuthBloc() : super(AuthInitial()) {
    on<AuthLogin>(_onLogin);
    on<AuthRegister>(_onRegister);
    on<GetCurrentUser>(_onGetCurrent);
    on<AuthLogout>(_onLogout);
  }

  Future<void> _onLogin(AuthLogin event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    final result = await _authRepository.signIn(
      email: event.param.email,
      password: event.param.password,
    );
    _handleResult(result, emit);
  }

  Future<void> _onRegister(AuthRegister event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    final result = await _authRepository.signUp(
      name: event.param.name,
      email: event.param.email,
      password: event.param.password,
    );
    _handleResult(result, emit);
  }

  Future<void> _onGetCurrent(
    GetCurrentUser event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    final result = await _authRepository.getCurrentUser();
    _handleResult(result, emit);
  }

  Future<void> _onLogout(AuthLogout event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    final result = await _authRepository.signOut();
    result.fold(
      (failure) => emit(AuthFailed(message: _mapFailureToMessage(failure))),
      (_) => emit(AuthInitial()),
    );
  }

  void _handleResult(
    Either<AuthFailure, UserModel?> result,
    Emitter<AuthState> emit,
  ) {
    result.fold(
      (failure) => emit(AuthFailed(message: _mapFailureToMessage(failure))),
      (user) {
        if (user != null) {
          emit(AuthSuccess(user: user));
        } else {
          emit(AuthFailed(message: 'User not found'));
        }
      },
    );
  }

  String _mapFailureToMessage(AuthFailure failure) {
    if (failure is InvalidEmailOrPassword) {
      return 'Invalid email or password';
    } else if (failure is EmailAlreadyInUse) {
      return 'Email already in use';
    } else if (failure is WeakPassword) {
      return 'Password must be at least 6 characters';
    } else if (failure is ServerFailure) {
      return failure.message;
    } else {
      return 'An error occurred';
    }
  }
}

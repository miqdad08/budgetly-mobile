import 'package:equatable/equatable.dart';

abstract class AuthFailure extends Equatable {
  const AuthFailure();

  @override
  List<Object> get props => [];
}

class ServerFailure extends AuthFailure {
  final String message;

  const ServerFailure(this.message);

  @override
  List<Object> get props => [message];
}

class NetworkFailure extends AuthFailure {
  const NetworkFailure();
}

class InvalidEmailOrPassword extends AuthFailure {
  const InvalidEmailOrPassword();
}

class EmailAlreadyInUse extends AuthFailure {
  const EmailAlreadyInUse();
}

class WeakPassword extends AuthFailure {
  const WeakPassword();
}

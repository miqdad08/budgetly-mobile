part of 'home_bloc.dart';

abstract class HomeEvent extends Equatable {
  const HomeEvent();
  @override
  List<Object> get props => [];
}

class LoadHomeStats extends HomeEvent {
  final String userId;
  const LoadHomeStats(this.userId);
}

class RefreshHomeStats extends HomeEvent {
  final String userId;
  const RefreshHomeStats(this.userId);
}
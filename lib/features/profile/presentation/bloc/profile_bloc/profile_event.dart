part of 'profile_bloc.dart';

abstract class ProfileEvent extends Equatable {
  const ProfileEvent();
  @override
  List<Object?> get props => [];
}

class LoadProfileData extends ProfileEvent {
  final String userId;
  const LoadProfileData(this.userId);
}

class RefreshProfileData extends ProfileEvent {
  final String userId;
  const RefreshProfileData(this.userId);
}
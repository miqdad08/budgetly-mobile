import 'package:budgetly/features/profile/data/profile_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';

import '../../../../../injection.dart';
import '../../../../finance/domain/account.dart';
import '../../../../finance/domain/category.dart';

part 'profile_event.dart';

part 'profile_state.dart';

class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  final ProfileRepository _profileRepo = getIt<ProfileRepository>();

  ProfileBloc() : super(ProfileInitial()) {
    on<LoadProfileData>(_onLoad);
    on<RefreshProfileData>(_onRefresh);
  }

  Future<void> _onLoad(
    LoadProfileData event,
    Emitter<ProfileState> emit,
  ) async {
    emit(ProfileLoading());

    final accountsResult = await _profileRepo.getUserAccounts(event.userId);
    final categoriesResult = await _profileRepo.getUserCategories(event.userId);

    List<Account> accounts = [];
    List<Category> categories = [];

    bool hasError = false;
    String errorMessage = '';

    accountsResult.fold((failure) {
      hasError = true;
      errorMessage = failure.message;
    }, (accs) => accounts = accs);

    if (!hasError) {
      categoriesResult.fold((failure) {
        hasError = true;
        errorMessage = failure.message;
      }, (cats) => categories = cats);
    }

    if (hasError) {
      emit(ProfileError(errorMessage));
    } else {
      emit(ProfileLoaded(accounts: accounts, categories: categories));
    }
  }

  Future<void> _onRefresh(
    RefreshProfileData event,
    Emitter<ProfileState> emit,
  ) async {
    add(LoadProfileData(event.userId));
  }
}

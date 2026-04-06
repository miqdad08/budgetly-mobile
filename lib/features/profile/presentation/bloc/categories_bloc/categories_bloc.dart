import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../../../injection.dart';
import '../../../../finance/domain/category.dart';
import '../../../data/profile_repository.dart';

part 'categories_event.dart';

part 'categories_state.dart';

class CategoriesBloc extends Bloc<CategoriesEvent, CategoriesState> {
  final ProfileRepository _profileRepo = getIt<ProfileRepository>();

  CategoriesBloc() : super(CategoriesInitial()) {
    on<LoadCategories>(_onLoadCategories);
    on<AddCategory>(_onAddCategory);
    on<UpdateCategory>(_onUpdateCategory);
    on<DeleteCategory>(_onDeleteCategory);
  }

  Future<void> _onLoadCategories(
    LoadCategories event,
    Emitter<CategoriesState> emit,
  ) async {
    emit(CategoriesLoading());
    final result = await _profileRepo.getUserCategories(
      event.userId,
      categoryType: event.categoryType,
    );
    result.fold(
      (failure) => emit(CategoriesFailure(failure.message)),
      (categories) => emit(CategoriesLoaded(categories)),
    );
  }

  Future<void> _onAddCategory(
    AddCategory event,
    Emitter<CategoriesState> emit,
  ) async {
    emit(CategoriesLoading());
    final result = await _profileRepo.addCategory(
      userId: event.userId,
      name: event.name,
      type: event.type,
      icon: event.icon,
      color: event.color,
    );
    result.fold(
      (failure) => emit(CategoriesFailure(failure.message)),
      (_) => emit(CategoriesOperationSuccess()),
    );
  }

  Future<void> _onUpdateCategory(
    UpdateCategory event,
    Emitter<CategoriesState> emit,
  ) async {
    emit(CategoriesLoading());
    final result = await _profileRepo.updateCategory(
      categoryId: event.id,
      name: event.name,
      type: event.type,
      icon: event.icon,
      color: event.color,
    );
    result.fold(
      (failure) => emit(CategoriesFailure(failure.message)),
      (_) => emit(CategoriesOperationSuccess()),
    );
  }

  Future<void> _onDeleteCategory(
    DeleteCategory event,
    Emitter<CategoriesState> emit,
  ) async {
    emit(CategoriesLoading());
    final result = await _profileRepo.deleteCategory(event.id);
    result.fold(
      (failure) => emit(CategoriesFailure(failure.message)),
      (_) => emit(CategoriesOperationSuccess()),
    );
  }
}

part of 'categories_bloc.dart';

abstract class CategoriesEvent extends Equatable {
  const CategoriesEvent();

  @override
  List<Object?> get props => [];
}

class LoadCategories extends CategoriesEvent {
  final String userId;
  final String? categoryType;

  const LoadCategories(this.userId, {this.categoryType});
}

class AddCategory extends CategoriesEvent {
  final String userId;
  final String name;
  final String type;
  final String icon;
  final String color;

  const AddCategory({
    required this.userId,
    required this.name,
    required this.type,
    this.icon = 'category',
    this.color = 'slate',
  });
}

class UpdateCategory extends CategoriesEvent {
  final String userId;
  final int id;
  final String name;
  final String type;
  final String icon;
  final String color;

  const UpdateCategory({
    required this.userId,
    required this.id,
    required this.name,
    required this.type,
    required this.icon,
    required this.color,
  });
}

class DeleteCategory extends CategoriesEvent {
  final int id;

  const DeleteCategory(this.id);
}

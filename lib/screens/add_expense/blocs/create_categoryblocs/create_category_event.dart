part of 'create_category_bloc.dart';

sealed class CreateCategoryEvent extends Equatable {
  const CreateCategoryEvent();

  @override
  List<Object> get props => [];
}

class CreateCategory extends CreateCategoryEvent {
  final Category category;

  const CreateCategory({required this.category});

  @override
  List<Object> get props => [category];
}

class DeleteCategory extends CreateCategoryEvent {
  final String categoryId;

  const DeleteCategory({required this.categoryId});

  @override
  List<Object> get props => [categoryId];
}

class LoadCategories extends CreateCategoryEvent {
  const LoadCategories();
}

class ResetCategories extends CreateCategoryEvent {
  const ResetCategories();
}

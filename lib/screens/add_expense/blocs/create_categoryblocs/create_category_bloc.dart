import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:expense_repository/expense_repository.dart';

part 'create_category_event.dart';
part 'create_category_state.dart';

class CreateCategoryBloc
    extends Bloc<CreateCategoryEvent, CreateCategoryState> {
  final ExpenseRepository expenseRepository;

  CreateCategoryBloc(this.expenseRepository) : super(CreateCategoryInitial()) {
    on<LoadCategories>((event, emit) async {
      emit(CreateCategoryLoading());
      try {
        final customCats = await expenseRepository.getCategory();
        emit(CreateCategoryLoadSuccess(_mergeWithDefaults(customCats)));
      } catch (e) {
        emit(CreateCategoryFailure(message: 'Failed to load categories: $e'));
      }
    });

    on<CreateCategory>((event, emit) async {
      emit(CreateCategoryLoading());
      try {
        await expenseRepository.createCategory(event.category);
        final customCats = await expenseRepository.getCategory();
        emit(CreateCategoryLoadSuccess(_mergeWithDefaults(customCats)));
      } catch (e) {
        emit(CreateCategoryFailure(message: 'Failed to save category: $e'));
      }
    });

    on<DeleteCategory>((event, emit) async {
      emit(CreateCategoryLoading());
      try {
        await expenseRepository.deleteCategory(event.categoryId);
        final customCats = await expenseRepository.getCategory();
        emit(CreateCategoryLoadSuccess(_mergeWithDefaults(customCats)));
      } catch (e) {
        emit(CreateCategoryFailure(message: 'Failed to delete category: $e'));
      }
    });

    on<ResetCategories>((event, emit) {
      emit(CreateCategoryInitial());
    });
  }

  /// Combines the built-in categories with the signed-in user's custom
  /// Firestore categories, avoiding case-insensitive name duplicates per type.
  List<Category> _mergeWithDefaults(List<Category> customCategories) {
    final defaults = DefaultCategories.all;
    final seenKeys = <String>{
      for (final c in defaults) '${c.type.toLowerCase()}|${c.name.trim().toLowerCase()}',
    };

    final merged = List<Category>.from(defaults);
    for (final custom in customCategories) {
      final key = '${custom.type.toLowerCase()}|${custom.name.trim().toLowerCase()}';
      if (seenKeys.add(key)) {
        merged.add(custom);
      }
    }
    return merged;
  }
}

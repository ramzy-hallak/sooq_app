import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failures.dart';
import '../../domain/usecases/delete_category.dart';
import '../../domain/usecases/get_category_by_id.dart';
import 'category_details_state.dart';

class CategoryDetailsCubit extends Cubit<CategoryDetailsState> {
  CategoryDetailsCubit({
    required GetCategoryById getCategoryById,
    required DeleteCategory deleteCategory,
  }) : _getCategoryById = getCategoryById,
       _deleteCategory = deleteCategory,
       super(const CategoryDetailsInitial());

  final GetCategoryById _getCategoryById;
  final DeleteCategory _deleteCategory;

  Future<void> loadCategory(String id) async {
    if (state is CategoryDetailsLoading) return;

    emit(const CategoryDetailsLoading());

    final result = await _getCategoryById(id);
    if (isClosed) return;

    emit(
      result.fold((failure) {
        if (failure is NotFoundFailure) {
          return CategoryDetailsNotFound(failure.message);
        }
        return CategoryDetailsError(failure.message);
      }, (category) => CategoryDetailsLoaded(category)),
    );
  }

  Future<void> deleteCategory(String id) async {
    final currentState = state;
    if (currentState is! CategoryDetailsLoaded || currentState.isDeleting) {
      return;
    }

    emit(CategoryDetailsLoaded(currentState.category, isDeleting: true));

    final result = await _deleteCategory(id);
    if (isClosed) return;

    emit(
      result.fold(
        (failure) => CategoryDetailsLoaded(
          currentState.category,
          isDeleting: false,
          deleteErrorMessage: failure.message,
        ),
        (_) => const CategoryDetailsDeleted(),
      ),
    );
  }
}

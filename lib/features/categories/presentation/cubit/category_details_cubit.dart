import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failures.dart';
import '../../domain/usecases/get_category_by_id.dart';
import 'category_details_state.dart';

class CategoryDetailsCubit extends Cubit<CategoryDetailsState> {
  CategoryDetailsCubit({required GetCategoryById getCategoryById})
    : _getCategoryById = getCategoryById,
      super(const CategoryDetailsInitial());

  final GetCategoryById _getCategoryById;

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
}

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/usecases/get_categories.dart';
import 'categories_state.dart';

class CategoriesCubit extends Cubit<CategoriesState> {
  CategoriesCubit({required GetCategories getCategories})
    : _getCategories = getCategories,
      super(const CategoriesInitial());

  final GetCategories _getCategories;

  Future<void> loadCategories() async {
    // Ignore repeated calls while a request is already running.
    if (state is CategoriesLoading) return;

    emit(const CategoriesLoading());

    final result = await _getCategories();
    if (isClosed) return;

    emit(
      result.fold(
        (failure) => CategoriesError(failure.message),
        (categories) => categories.isEmpty
            ? const CategoriesEmpty()
            : CategoriesLoaded(categories),
      ),
    );
  }
}

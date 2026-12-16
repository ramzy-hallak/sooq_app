import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failures.dart';
import '../../domain/usecases/create_category.dart';
import '../../domain/usecases/update_category.dart';
import 'category_form_state.dart';

class CategoryFormCubit extends Cubit<CategoryFormState> {
  CategoryFormCubit({
    required CreateCategory createCategory,
    required UpdateCategory updateCategory,
  }) : _createCategory = createCategory,
       _updateCategory = updateCategory,
       super(const CategoryFormInitial());

  final CreateCategory _createCategory;
  final UpdateCategory _updateCategory;

  Future<void> submit({
    String? categoryId,
    required String name,
    String? description,
  }) async {
    // منع الإرسال المتكرر أثناء تنفيذ الطلب
    if (state is CategoryFormSubmitting) return;

    emit(const CategoryFormSubmitting());

    final isEditing = categoryId != null;
    final result = isEditing
        ? await _updateCategory(
            id: categoryId,
            name: name,
            description: description,
          )
        : await _createCategory(name: name, description: description);

    if (isClosed) return;

    emit(
      result.fold(
        (failure) => CategoryFormFailure(
          message: failure.message,
          fieldErrors: failure is ValidationFailure
              ? failure.fieldErrors
              : const {},
        ),
        (savedCategory) =>
            CategoryFormSuccess(category: savedCategory, isEditing: isEditing),
      ),
    );
  }
}

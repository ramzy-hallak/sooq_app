import '../../domain/entities/category_entity.dart';

sealed class CategoryFormState {
  const CategoryFormState();
}

class CategoryFormInitial extends CategoryFormState {
  const CategoryFormInitial();
}

class CategoryFormSubmitting extends CategoryFormState {
  const CategoryFormSubmitting();
}

class CategoryFormSuccess extends CategoryFormState {
  const CategoryFormSuccess({required this.category, required this.isEditing});

  final CategoryEntity category;
  final bool isEditing;
}

class CategoryFormFailure extends CategoryFormState {
  const CategoryFormFailure({
    required this.message,
    this.fieldErrors = const {},
  });

  final String message;
  final Map<String, String> fieldErrors;

  /// يبحث عن خطأ الحقل سواء أعاده الخادم بصيغة `body.name` أو `name`
  String? errorForField(String field) {
    return fieldErrors['body.$field'] ?? fieldErrors[field];
  }
}

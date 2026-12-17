import '../../domain/entities/product_entity.dart';

sealed class ProductFormState {
  const ProductFormState();
}

final class ProductFormInitial extends ProductFormState {
  const ProductFormInitial();
}

final class ProductFormSubmitting extends ProductFormState {
  const ProductFormSubmitting();
}

final class ProductFormSuccess extends ProductFormState {
  const ProductFormSuccess({required this.product, required this.isEditing});

  final ProductEntity product;
  final bool isEditing;
}

final class ProductFormFailure extends ProductFormState {
  const ProductFormFailure({
    required this.message,
    this.fieldErrors = const {},
  });

  final String message;
  final Map<String, String> fieldErrors;

  String? errorForField(String field) {
    return fieldErrors['body.$field'] ?? fieldErrors[field];
  }
}

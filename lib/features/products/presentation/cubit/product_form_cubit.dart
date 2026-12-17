import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failures.dart';
import '../../domain/usecases/create_product.dart';
import '../../domain/usecases/update_product.dart';
import 'product_form_state.dart';

class ProductFormCubit extends Cubit<ProductFormState> {
  ProductFormCubit({required this.createProduct, required this.updateProduct})
    : super(const ProductFormInitial());

  final CreateProduct createProduct;
  final UpdateProduct updateProduct;

  void clearFailure() {
    if (state is ProductFormFailure) {
      emit(const ProductFormInitial());
    }
  }

  Future<void> submit({
    String? productId,
    required String name,
    String? description,
    required num price,
    required int quantity,
    required String categoryId,
  }) async {
    // منع الإرسال المتكرر أثناء تنفيذ الطلب
    if (state is ProductFormSubmitting) return;

    emit(const ProductFormSubmitting());

    final isEditing = productId != null;
    final result = isEditing
        ? await updateProduct(
            UpdateProductParams(
              id: productId,
              name: name,
              description: description,
              price: price,
              quantity: quantity,
              categoryId: categoryId,
            ),
          )
        : await createProduct(
            CreateProductParams(
              name: name,
              description: description,
              price: price,
              quantity: quantity,
              categoryId: categoryId,
            ),
          );

    if (isClosed) return;

    emit(
      result.fold(
        (failure) => ProductFormFailure(
          message: failure.message,
          fieldErrors: failure is ValidationFailure
              ? failure.fieldErrors
              : const {},
        ),
        (savedProduct) =>
            ProductFormSuccess(product: savedProduct, isEditing: isEditing),
      ),
    );
  }
}

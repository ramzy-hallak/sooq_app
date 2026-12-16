import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sooq_app/core/error/failures.dart';
import 'package:sooq_app/features/products/domain/usecases/get_product_by_id.dart';
import 'package:sooq_app/features/products/presentation/cubit/product_details_state.dart';

class ProductDetailsCubit extends Cubit<ProductDetailsState> {
  ProductDetailsCubit({required GetProductById getProductById})
    : _getProductById = getProductById,
      super(const ProductDetailsInitial());

  final GetProductById _getProductById;
  String? _lastId;

  Future<void> loadProduct(String id) async {
    final cleanId = id.trim();
    _lastId = cleanId;

    if (cleanId.isEmpty) {
      emit(const ProductDetailsNotFound(message: 'معرّف المنتج غير صالح'));
      return;
    }

    emit(const ProductDetailsLoading());

    final result = await _getProductById(cleanId);
    if (isClosed) return;

    result.fold((failure) {
      if (failure is NotFoundFailure) {
        emit(ProductDetailsNotFound(message: failure.message));
      } else {
        emit(ProductDetailsError(failure));
      }
    }, (product) => emit(ProductDetailsLoaded(product)));
  }

  Future<void> retry() async {
    final id = _lastId;
    if (id != null && id.isNotEmpty) {
      await loadProduct(id);
    }
  }
}

import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/usecases/get_products.dart';
import 'products_state.dart';

class ProductsCubit extends Cubit<ProductsState> {
  ProductsCubit({required GetProducts getProducts})
    : _getProducts = getProducts,
      super(const ProductsState());

  final GetProducts _getProducts;
  CancelToken? _cancelToken;

  Future<void> loadProducts({int page = 1, int limit = 10}) async {
    _cancelToken?.cancel();
    _cancelToken = CancelToken();

    emit(state.copyWith(status: ProductsStatus.loading, clearError: true));

    final result = await _getProducts(
      GetProductsParams(
        page: page,
        limit: limit,
        search: state.searchQuery,
        categoryId: state.selectedCategoryId,
        cancelToken: _cancelToken,
      ),
    );

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: ProductsStatus.failure,
          errorMessage: failure.message,
        ),
      ),
      (productsPage) => emit(
        state.copyWith(
          status: ProductsStatus.success,
          products: productsPage.items,
          clearError: true,
        ),
      ),
    );
  }

  Future<void> searchProducts(String query) async {
    emit(state.copyWith(searchQuery: query));
    await loadProducts();
  }

  Future<void> selectCategory(String? categoryId) async {
    if (categoryId == null || categoryId.isEmpty) {
      emit(state.copyWith(clearSelectedCategory: true));
    } else {
      emit(state.copyWith(selectedCategoryId: categoryId));
    }
    await loadProducts();
  }

  @override
  Future<void> close() {
    _cancelToken?.cancel();
    return super.close();
  }
}

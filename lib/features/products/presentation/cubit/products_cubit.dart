import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sooq_app/features/products/domain/usecases/get_products.dart';
import 'package:sooq_app/features/products/presentation/cubit/products_state.dart';

class ProductsCubit extends Cubit<ProductsState> {
  ProductsCubit({required GetProducts getProducts})
    : _getProducts = getProducts,
      super(const ProductsState());

  final GetProducts _getProducts;

  Future<void> loadProducts({
    int page = 1,
    int limit = 10,
    String? search,
  }) async {
    final activeSearch = search ?? state.searchQuery;

    emit(
      state.copyWith(
        status: ProductsStatus.loading,
        clearError: true,
        page: page,
        limit: limit,
        searchQuery: activeSearch,
      ),
    );

    final result = await _getProducts(
      GetProductsParams(page: page, limit: limit, search: activeSearch),
    );

    if (isClosed) return;

    result.fold(
      (failure) {
        emit(
          state.copyWith(
            status: ProductsStatus.failure,
            errorMessage: failure.message,
          ),
        );
      },
      (productsPage) {
        var items = productsPage.items;
        if (activeSearch.trim().isNotEmpty) {
          final q = activeSearch.trim().toLowerCase();
          items = items
              .where(
                (p) =>
                    p.name.toLowerCase().contains(q) ||
                    (p.description?.toLowerCase().contains(q) ?? false),
              )
              .toList(growable: false);
        }

        final paginationMap = productsPage.pagination;

        emit(
          state.copyWith(
            status: ProductsStatus.success,
            products: List.unmodifiable(items),
            page: _toInt(paginationMap['page']) ?? page,
            limit: _toInt(paginationMap['limit']) ?? limit,
            totalItems: _toInt(
              paginationMap['total'] ?? paginationMap['totalItems'],
            ),
            totalPages: _toInt(paginationMap['totalPages']),
            clearError: true,
          ),
        );
      },
    );
  }

  Future<void> searchProducts(String query) {
    return loadProducts(page: 1, limit: state.limit, search: query);
  }

  Future<void> refresh() {
    return loadProducts(
      page: state.page,
      limit: state.limit,
      search: state.searchQuery,
    );
  }

  static int? _toInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value.toString().trim());
  }
}

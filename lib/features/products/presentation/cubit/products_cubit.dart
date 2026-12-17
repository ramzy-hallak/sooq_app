import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sooq_app/features/products/domain/usecases/get_products.dart';
import 'package:sooq_app/features/products/presentation/cubit/products_state.dart';

class ProductsCubit extends Cubit<ProductsState> {
  ProductsCubit({
    required GetProducts getProducts,
    Duration debounceDuration = const Duration(milliseconds: 400),
  }) : _getProducts = getProducts,
       _debounceDuration = debounceDuration,
       super(const ProductsState());

  final GetProducts _getProducts;
  final Duration _debounceDuration;

  Timer? _debounceTimer;

  /// Only the response of the latest request is applied.
  int _requestSequence = 0;

  /// The last page requested. It differs from `state.page` after a failure,
  /// so a retry repeats the request that failed.
  int _targetPage = 1;

  /// Returns an error message, or `null` if the price range is valid.
  static String? validatePriceRange(num? minPrice, num? maxPrice) {
    if (minPrice != null && minPrice < 0) {
      return 'الحد الأدنى للسعر لا يمكن أن يكون سالباً';
    }
    if (maxPrice != null && maxPrice < 0) {
      return 'الحد الأقصى للسعر لا يمكن أن يكون سالباً';
    }
    if (minPrice != null && maxPrice != null && minPrice > maxPrice) {
      return 'الحد الأدنى للسعر لا يمكن أن يتجاوز الحد الأقصى';
    }
    return null;
  }

  /// Loads [page] with the current search and filters.
  Future<void> loadProducts({int page = 1}) {
    return _load(
      page: page,
      search: state.searchQuery,
      categoryId: state.categoryId,
      minPrice: state.minPrice,
      maxPrice: state.maxPrice,
    );
  }

  Future<void> goToPage(int page) {
    final totalPages = state.totalPages;
    if (page < 1 || (totalPages != null && page > totalPages)) {
      return Future.value();
    }
    return loadProducts(page: page);
  }

  void onSearchChanged(String query) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(_debounceDuration, () {
      if (!isClosed) searchProducts(query);
    });
  }

  Future<void> searchProducts(String query) {
    return _load(
      page: 1,
      search: query,
      categoryId: state.categoryId,
      minPrice: state.minPrice,
      maxPrice: state.maxPrice,
    );
  }

  /// Applies category and price filters together. A `null` value is not sent.
  Future<void> applyFilters({
    String? categoryId,
    num? minPrice,
    num? maxPrice,
  }) {
    final trimmed = categoryId?.trim();
    return _load(
      page: 1,
      search: state.searchQuery,
      categoryId: (trimmed == null || trimmed.isEmpty) ? null : trimmed,
      minPrice: minPrice,
      maxPrice: maxPrice,
    );
  }

  Future<void> clearFilters() {
    return _load(
      page: 1,
      search: '',
      categoryId: null,
      minPrice: null,
      maxPrice: null,
    );
  }

  /// Repeats the last requested page. Used for pull-to-refresh and retry.
  Future<void> refresh() => loadProducts(page: _targetPage);

  /// Refreshes after a successful mutation without discarding the active query.
  /// If the last item on the current page was removed, move to the prior page.
  Future<void> refreshAfterMutation() async {
    final requestedPage = state.page;
    await loadProducts(page: requestedPage);
    if (!isClosed &&
        state.status == ProductsStatus.success &&
        state.products.isEmpty &&
        state.page > 1) {
      await loadProducts(page: state.page - 1);
    }
  }

  Future<void> _load({
    required int page,
    required String search,
    required String? categoryId,
    required num? minPrice,
    required num? maxPrice,
  }) async {
    final priceError = validatePriceRange(minPrice, maxPrice);
    if (priceError != null) {
      // Invalid input is not applied, and a running request is not affected.
      emit(state.copyWith(priceError: priceError));
      return;
    }

    _debounceTimer?.cancel();
    final requestId = ++_requestSequence;
    _targetPage = page;

    emit(
      state.copyWith(
        status: ProductsStatus.loading,
        clearError: true,
        clearPriceError: true,
        searchQuery: search,
        categoryId: categoryId,
        clearCategoryId: categoryId == null,
        minPrice: minPrice,
        clearMinPrice: minPrice == null,
        maxPrice: maxPrice,
        clearMaxPrice: maxPrice == null,
      ),
    );

    final result = await _getProducts(
      GetProductsParams(
        page: page,
        limit: state.limit,
        search: search,
        categoryId: categoryId,
        minPrice: minPrice,
        maxPrice: maxPrice,
      ),
    );

    if (isClosed || requestId != _requestSequence) return;

    result.fold(
      // The shown products and `page` stay as they were.
      (failure) => emit(
        state.copyWith(
          status: ProductsStatus.failure,
          errorMessage: failure.message,
        ),
      ),
      (productsPage) {
        final pagination = productsPage.pagination;
        emit(
          state.copyWith(
            status: ProductsStatus.success,
            products: List.unmodifiable(productsPage.items),
            page: _toInt(pagination['page']) ?? page,
            limit: _toInt(pagination['limit']),
            totalItems: _toInt(pagination['total'] ?? pagination['totalItems']),
            totalPages: _toInt(pagination['totalPages']),
            clearError: true,
          ),
        );
      },
    );
  }

  @override
  Future<void> close() {
    _debounceTimer?.cancel();
    return super.close();
  }

  static int? _toInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value.toString().trim());
  }
}

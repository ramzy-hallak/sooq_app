import '../../domain/entities/product_entity.dart';

enum ProductsStatus { initial, loading, success, failure }

class ProductsState {
  const ProductsState({
    this.status = ProductsStatus.initial,
    this.products = const [],
    this.searchQuery = '',
    this.selectedCategoryId,
    this.errorMessage,
  });

  final ProductsStatus status;
  final List<ProductEntity> products;
  final String searchQuery;
  final String? selectedCategoryId;
  final String? errorMessage;

  ProductsState copyWith({
    ProductsStatus? status,
    List<ProductEntity>? products,
    String? searchQuery,
    String? selectedCategoryId,
    bool clearSelectedCategory = false,
    String? errorMessage,
    bool clearError = false,
  }) {
    return ProductsState(
      status: status ?? this.status,
      products: products ?? this.products,
      searchQuery: searchQuery ?? this.searchQuery,
      selectedCategoryId: clearSelectedCategory
          ? null
          : (selectedCategoryId ?? this.selectedCategoryId),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

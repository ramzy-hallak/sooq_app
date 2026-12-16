import 'package:sooq_app/features/products/domain/entities/product_entity.dart';

enum ProductsStatus { initial, loading, success, failure }

class ProductsState {
  const ProductsState({
    this.status = ProductsStatus.initial,
    this.products = const <ProductEntity>[],
    this.errorMessage,
    this.page = 1,
    this.limit = 10,
    this.totalItems,
    this.totalPages,
    this.searchQuery = '',
  });

  final ProductsStatus status;
  final List<ProductEntity> products;
  final String? errorMessage;
  final int page;
  final int limit;
  final int? totalItems;
  final int? totalPages;
  final String searchQuery;

  bool get hasNextPage =>
      totalPages != null ? page < totalPages! : products.length >= limit;

  ProductsState copyWith({
    ProductsStatus? status,
    List<ProductEntity>? products,
    String? errorMessage,
    bool clearError = false,
    int? page,
    int? limit,
    int? totalItems,
    int? totalPages,
    String? searchQuery,
  }) {
    return ProductsState(
      status: status ?? this.status,
      products: products ?? this.products,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      page: page ?? this.page,
      limit: limit ?? this.limit,
      totalItems: totalItems ?? this.totalItems,
      totalPages: totalPages ?? this.totalPages,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }
}

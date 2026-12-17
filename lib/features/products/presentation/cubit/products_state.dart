import 'package:sooq_app/features/products/domain/entities/product_entity.dart';

enum ProductsStatus { initial, loading, success, failure }

class ProductsState {
  const ProductsState({
    this.status = ProductsStatus.initial,
    this.products = const <ProductEntity>[],
    this.errorMessage,
    this.priceError,
    this.page = 1,
    this.limit = 10,
    this.totalItems,
    this.totalPages,
    this.searchQuery = '',
    this.categoryId,
    this.minPrice,
    this.maxPrice,
  });

  final ProductsStatus status;
  final List<ProductEntity> products;
  final String? errorMessage;

  /// Validation error of the price inputs. It does not affect the results.
  final String? priceError;

  /// The page of [products] currently shown.
  final int page;
  final int limit;
  final int? totalItems;
  final int? totalPages;
  final String searchQuery;
  final String? categoryId;
  final num? minPrice;
  final num? maxPrice;

  bool get hasPreviousPage => page > 1;

  bool get hasNextPage => totalPages != null && page < totalPages!;

  ProductsState copyWith({
    ProductsStatus? status,
    List<ProductEntity>? products,
    String? errorMessage,
    bool clearError = false,
    String? priceError,
    bool clearPriceError = false,
    int? page,
    int? limit,
    int? totalItems,
    int? totalPages,
    String? searchQuery,
    String? categoryId,
    bool clearCategoryId = false,
    num? minPrice,
    bool clearMinPrice = false,
    num? maxPrice,
    bool clearMaxPrice = false,
  }) {
    return ProductsState(
      status: status ?? this.status,
      products: products ?? this.products,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      priceError: clearPriceError ? null : (priceError ?? this.priceError),
      page: page ?? this.page,
      limit: limit ?? this.limit,
      totalItems: totalItems ?? this.totalItems,
      totalPages: totalPages ?? this.totalPages,
      searchQuery: searchQuery ?? this.searchQuery,
      categoryId: clearCategoryId ? null : (categoryId ?? this.categoryId),
      minPrice: clearMinPrice ? null : (minPrice ?? this.minPrice),
      maxPrice: clearMaxPrice ? null : (maxPrice ?? this.maxPrice),
    );
  }
}

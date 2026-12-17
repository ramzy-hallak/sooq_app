import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../repositories/products_repository.dart';

class GetProductsParams {
  const GetProductsParams({
    this.page = 1,
    this.limit = 10,
    this.search,
    this.categoryId,
    this.minPrice,
    this.maxPrice,
  });

  final int page;
  final int limit;
  final String? search;
  final String? categoryId;
  final num? minPrice;
  final num? maxPrice;
}

class GetProducts {
  const GetProducts(this.repository);

  final ProductsRepository repository;

  Future<Either<Failure, ProductsPage>> call(GetProductsParams params) {
    return repository.getProducts(
      page: params.page,
      limit: params.limit,
      search: params.search,
      categoryId: params.categoryId,
      minPrice: params.minPrice,
      maxPrice: params.maxPrice,
    );
  }
}

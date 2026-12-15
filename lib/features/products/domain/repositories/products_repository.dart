import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../entities/product_entity.dart';

class ProductsPage {
  const ProductsPage({required this.items, required this.pagination});

  final List<ProductEntity> items;
  final Map<String, dynamic> pagination;
}

abstract class ProductsRepository {
  Future<Either<Failure, ProductEntity>> getProductById(
    String id, {
    CancelToken? cancelToken,
  });
  Future<Either<Failure, ProductsPage>> getProducts({
    int page = 1,
    int limit = 10,
    String? search,
    String? categoryId,
    CancelToken? cancelToken,
  });
}

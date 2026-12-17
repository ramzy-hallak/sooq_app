import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../entities/product_entity.dart';

class ProductsPage {
  const ProductsPage({required this.items, required this.pagination});

  final List<ProductEntity> items;
  final Map<String, dynamic> pagination;
}

abstract class ProductsRepository {
  Future<Either<Failure, ProductEntity>> getProductById(String id);

  Future<Either<Failure, ProductsPage>> getProducts({
    int page = 1,
    int limit = 10,
    String? search,
    String? categoryId,
    num? minPrice,
    num? maxPrice,
  });

  Future<Either<Failure, ProductEntity>> createProduct({
    required String name,
    String? description,
    required num price,
    required int quantity,
    required String categoryId,
  });

  Future<Either<Failure, ProductEntity>> updateProduct({
    required String id,
    required String name,
    String? description,
    required num price,
    required int quantity,
    required String categoryId,
  });

  Future<Either<Failure, Unit>> deleteProduct(String id);
}

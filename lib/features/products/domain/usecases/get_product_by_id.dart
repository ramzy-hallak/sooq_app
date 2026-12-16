import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';
import 'package:sooq_app/core/error/failures.dart';
import 'package:sooq_app/features/products/domain/entities/product_entity.dart';
import 'package:sooq_app/features/products/domain/repositories/products_repository.dart';

class GetProductById {
  const GetProductById(this._repository);

  final ProductsRepository _repository;

  Future<Either<Failure, ProductEntity>> call(
    String id, {
    CancelToken? cancelToken,
  }) {
    return _repository.getProductById(id, cancelToken: cancelToken);
  }
}

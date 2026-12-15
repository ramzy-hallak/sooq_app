import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/error/api_error_mapper.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/product_entity.dart';
import '../../domain/repositories/products_repository.dart';
import '../datasources/products_remote_data_source.dart';
import '../models/product_model.dart';

class ProductsRepositoryImpl implements ProductsRepository {
  const ProductsRepositoryImpl({required this.remoteDataSource});

  final ProductsRemoteDataSource remoteDataSource;

  @override
  Future<Either<Failure, ProductEntity>> getProductById(
    String productId, {
    CancelToken? cancelToken,
  }) async {
    try {
      final result = await remoteDataSource.fetchProductById(
        productId,
        cancelToken: cancelToken,
      );

      return Right(ProductModel.fromJson(result));
    } on DioException catch (e) {
      return Left(ApiErrorMapper.fromDioException(e));
    } on FormatException {
      return const Left(ServerFailure('تعذر قراءة بيانات المنتج بشكل سليم.'));
    } catch (e) {
      return Left(ApiErrorMapper.fromException(e));
    }
  }

  @override
  Future<Either<Failure, ProductsPage>> getProducts({
    int page = 1,
    int limit = 10,
    String? search,
    String? categoryId,
    CancelToken? cancelToken,
  }) async {
    try {
      final result = await remoteDataSource.fetchProducts(
        page: page,
        limit: limit,
        search: search,
        categoryId: categoryId,
        cancelToken: cancelToken,
      );

      final products = result.items
          .map(ProductModel.fromJson)
          .toList(growable: false);

      return Right(
        ProductsPage(items: products, pagination: result.pagination),
      );
    } on DioException catch (e) {
      return Left(ApiErrorMapper.fromDioException(e));
    } on FormatException {
      return const Left(ServerFailure('تعذر قراءة بيانات المنتجات بشكل سليم.'));
    } catch (e) {
      return Left(ApiErrorMapper.fromException(e));
    }
  }
}

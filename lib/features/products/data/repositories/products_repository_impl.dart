import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/network/dio_failure_mapper.dart';
import '../../domain/entities/product_entity.dart';
import '../../domain/repositories/products_repository.dart';
import '../datasources/products_remote_data_source.dart';
import '../models/product_model.dart';

class ProductsRepositoryImpl implements ProductsRepository {
  const ProductsRepositoryImpl({required this.remoteDataSource});

  final ProductsRemoteDataSource remoteDataSource;

  @override
  Future<Either<Failure, ProductsPage>> getProducts({
    int page = 1,
    int limit = 10,
    String? search,
    String? categoryId,
    num? minPrice,
    num? maxPrice,
  }) async {
    try {
      // Search and filters are applied by the server. Filtering the page again
      // here would hide results and break the pagination numbers.
      final payload = await remoteDataSource.fetchProducts(
        page: page,
        limit: limit,
        search: search,
        categoryId: categoryId,
        minPrice: minPrice,
        maxPrice: maxPrice,
      );

      final products = payload.items
          .map<ProductEntity>(ProductModel.fromJson)
          .toList(growable: false);

      final totalItems = payload.totalItems ?? products.length;
      final totalPages =
          payload.totalPages ??
          (limit > 0 && totalItems > 0 ? (totalItems / limit).ceil() : 1);

      return Right(
        ProductsPage(
          items: products,
          pagination: <String, dynamic>{
            'page': payload.page,
            'limit': payload.limit,
            'total': totalItems,
            'totalItems': totalItems,
            'totalPages': totalPages,
          },
        ),
      );
    } on DioException catch (e) {
      return Left(mapDioException(e));
    } catch (_) {
      return const Left(ServerFailure('استجابة غير صالحة من الخادم'));
    }
  }

  @override
  Future<Either<Failure, ProductEntity>> getProductById(String id) async {
    try {
      final json = await remoteDataSource.fetchProduct(id);
      return Right(ProductModel.fromJson(json));
    } on DioException catch (e) {
      return Left(mapDioException(e));
    } catch (_) {
      return const Left(ServerFailure('استجابة غير صالحة من الخادم'));
    }
  }

  @override
  Future<Either<Failure, ProductEntity>> createProduct({
    required String name,
    String? description,
    required num price,
    required int quantity,
    required String categoryId,
  }) async {
    try {
      final json = await remoteDataSource.createProduct(
        name: name,
        description: description,
        price: price,
        quantity: quantity,
        categoryId: categoryId,
      );
      return Right(ProductModel.fromJson(json));
    } on DioException catch (e) {
      return Left(mapDioException(e));
    } catch (_) {
      return const Left(ServerFailure('استجابة غير صالحة من الخادم'));
    }
  }

  @override
  Future<Either<Failure, ProductEntity>> updateProduct({
    required String id,
    required String name,
    String? description,
    required num price,
    required int quantity,
    required String categoryId,
  }) async {
    try {
      final json = await remoteDataSource.updateProduct(
        id: id,
        name: name,
        description: description,
        price: price,
        quantity: quantity,
        categoryId: categoryId,
      );
      return Right(ProductModel.fromJson(json));
    } on DioException catch (e) {
      return Left(mapDioException(e));
    } catch (_) {
      return const Left(ServerFailure('استجابة غير صالحة من الخادم'));
    }
  }

  @override
  Future<Either<Failure, Unit>> deleteProduct(String id) async {
    try {
      await remoteDataSource.deleteProduct(id);
      return const Right(unit);
    } on DioException catch (e) {
      return Left(mapDioException(e));
    } catch (_) {
      return const Left(ServerFailure('استجابة غير صالحة من الخادم'));
    }
  }
}

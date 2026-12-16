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
    CancelToken? cancelToken,
  }) async {
    try {
      final payload = await remoteDataSource.fetchProducts(
        page: page,
        limit: limit,
        cancelToken: cancelToken,
      );

      var products = payload.items
          .map<ProductEntity>(ProductModel.fromJson)
          .toList(growable: false);

      if (categoryId != null && categoryId.trim().isNotEmpty) {
        final targetCat = categoryId.trim();
        products = products
            .where((p) => p.categoryId == targetCat)
            .toList(growable: false);
      }

      if (search != null && search.trim().isNotEmpty) {
        final query = search.trim().toLowerCase();
        products = products
            .where(
              (p) =>
                  p.name.toLowerCase().contains(query) ||
                  (p.description?.toLowerCase().contains(query) ?? false),
            )
            .toList(growable: false);
      }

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
  Future<Either<Failure, ProductEntity>> getProductById(
    String id, {
    CancelToken? cancelToken,
  }) async {
    try {
      final json = await remoteDataSource.fetchProduct(
        id,
        cancelToken: cancelToken,
      );
      return Right(ProductModel.fromJson(json));
    } on DioException catch (e) {
      return Left(mapDioException(e));
    } catch (_) {
      return const Left(ServerFailure('استجابة غير صالحة من الخادم'));
    }
  }
}

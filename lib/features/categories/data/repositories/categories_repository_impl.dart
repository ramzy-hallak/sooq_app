import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/network/dio_failure_mapper.dart';
import '../../domain/entities/category_entity.dart';
import '../../domain/repositories/categories_repository.dart';
import '../datasources/categories_remote_data_source.dart';
import '../models/category_model.dart';

class CategoriesRepositoryImpl implements CategoriesRepository {
  const CategoriesRepositoryImpl({required this.remoteDataSource});

  final CategoriesRemoteDataSource remoteDataSource;

  @override
  Future<Either<Failure, List<CategoryEntity>>> getCategories() async {
    try {
      final items = await remoteDataSource.fetchCategories();
      final categories = items
          .map<CategoryEntity>(CategoryModel.fromJson)
          .toList(growable: false);
      return Right(categories);
    } on DioException catch (e) {
      return Left(mapDioException(e));
    } catch (_) {
      return const Left(ServerFailure('استجابة غير صالحة من الخادم'));
    }
  }

  @override
  Future<Either<Failure, CategoryEntity>> getCategoryById(
    dynamic id, {
    CancelToken? cancelToken,
  }) async {
    try {
      final items = await remoteDataSource.fetchCategories();
      final item = items.cast<dynamic>().firstWhere(
        (item) {
          if (item is Map) {
            final itemId = item['id'] ?? item['_id'] ?? item['categoryId'];
            return itemId?.toString() == id.toString();
          }
          return false;
        },
        orElse: () => null,
      );

      if (item == null) {
        return const Left(ServerFailure('الفئة غير موجودة'));
      }

      return Right(CategoryModel.fromJson(item));
    } on DioException catch (e) {
      return Left(mapDioException(e));
    } catch (_) {
      return const Left(ServerFailure('استجابة غير صالحة من الخادم'));
    }
  }
}

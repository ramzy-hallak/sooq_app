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
  Future<Either<Failure, CategoryEntity>> getCategoryById(String id) async {
    try {
      final json = await remoteDataSource.fetchCategory(id);
      return Right(CategoryModel.fromJson(json));
    } on DioException catch (e) {
      return Left(mapDioException(e));
    } catch (_) {
      return const Left(ServerFailure('استجابة غير صالحة من الخادم'));
    }
  }

  @override
  Future<Either<Failure, CategoryEntity>> createCategory({
    required String name,
    String? description,
  }) async {
    try {
      final json = await remoteDataSource.createCategory(
        _buildWritePayload(name: name, description: description),
      );
      return Right(CategoryModel.fromJson(json));
    } on DioException catch (e) {
      return Left(mapDioException(e));
    } catch (_) {
      return const Left(ServerFailure('استجابة غير صالحة من الخادم'));
    }
  }

  @override
  Future<Either<Failure, CategoryEntity>> updateCategory({
    required String id,
    required String name,
    String? description,
  }) async {
    try {
      final json = await remoteDataSource.updateCategory(
        id,
        _buildWritePayload(name: name, description: description),
      );
      return Right(CategoryModel.fromJson(json));
    } on DioException catch (e) {
      return Left(mapDioException(e));
    } catch (_) {
      return const Left(ServerFailure('استجابة غير صالحة من الخادم'));
    }
  }

  @override
  Future<Either<Failure, Unit>> deleteCategory(String id) async {
    try {
      await remoteDataSource.deleteCategory(id);
      return const Right(unit);
    } on DioException catch (e) {
      return Left(mapDioException(e));
    } catch (_) {
      return const Left(ServerFailure('استجابة غير صالحة من الخادم'));
    }
  }

  Map<String, dynamic> _buildWritePayload({
    required String name,
    String? description,
  }) {
    final trimmedDescription = description?.trim();
    return <String, dynamic>{
      'name': name.trim(),
      'description': (trimmedDescription == null || trimmedDescription.isEmpty)
          ? null
          : trimmedDescription,
    };
  }
}

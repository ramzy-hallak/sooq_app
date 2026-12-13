import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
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
      return Left(_mapDioException(e));
    } catch (_) {
      // Unexpected response shape or JSON parsing error.
      return const Left(ServerFailure('استجابة غير صالحة من الخادم'));
    }
  }

  Failure _mapDioException(DioException e) {
    return switch (e.type) {
      DioExceptionType.cancel => const CancelledFailure('تم إلغاء الطلب'),
      DioExceptionType.connectionError ||
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout => const NetworkFailure(
        'تعذر الاتصال بالخادم، تحقق من الإنترنت',
      ),
      _ => ServerFailure('فشل جلب الفئات (${e.response?.statusCode ?? 'خطأ'})'),
    };
  }
}

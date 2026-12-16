import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../entities/category_entity.dart';

abstract interface class CategoriesRepository {
  Future<Either<Failure, List<CategoryEntity>>> getCategories();

  Future<Either<Failure, CategoryEntity>> getCategoryById(String id);

  Future<Either<Failure, CategoryEntity>> createCategory({
    required String name,
    String? description,
  });

  Future<Either<Failure, CategoryEntity>> updateCategory({
    required String id,
    required String name,
    String? description,
  });

  Future<Either<Failure, Unit>> deleteCategory(String id);
}

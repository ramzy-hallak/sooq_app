import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../entities/category_entity.dart';
import '../repositories/categories_repository.dart';

class GetCategoryById {
  const GetCategoryById(this._repository);

  final CategoriesRepository _repository;

  Future<Either<Failure, CategoryEntity>> call(String id) {
    return _repository.getCategoryById(id);
  }
}

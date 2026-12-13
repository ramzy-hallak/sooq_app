import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../entities/category_entity.dart';
import '../repositories/categories_repository.dart';

class GetCategories {
  const GetCategories(this._repository);

  final CategoriesRepository _repository;

  Future<Either<Failure, List<CategoryEntity>>> call() =>
      _repository.getCategories();
}

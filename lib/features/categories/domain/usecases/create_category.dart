import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../entities/category_entity.dart';
import '../repositories/categories_repository.dart';

class CreateCategory {
  const CreateCategory(this._repository);

  final CategoriesRepository _repository;

  Future<Either<Failure, CategoryEntity>> call({
    required String name,
    String? description,
  }) {
    return _repository.createCategory(name: name, description: description);
  }
}

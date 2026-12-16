import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../entities/category_entity.dart';
import '../repositories/categories_repository.dart';

class UpdateCategory {
  const UpdateCategory(this._repository);

  final CategoriesRepository _repository;

  Future<Either<Failure, CategoryEntity>> call({
    required String id,
    required String name,
    String? description,
  }) {
    return _repository.updateCategory(
      id: id,
      name: name,
      description: description,
    );
  }
}

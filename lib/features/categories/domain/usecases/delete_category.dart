import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../repositories/categories_repository.dart';

class DeleteCategory {
  const DeleteCategory(this._repository);

  final CategoriesRepository _repository;

  Future<Either<Failure, Unit>> call(String id) {
    return _repository.deleteCategory(id);
  }
}

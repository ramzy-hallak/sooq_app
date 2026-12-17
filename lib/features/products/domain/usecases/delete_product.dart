import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../repositories/products_repository.dart';

class DeleteProduct {
  const DeleteProduct(this.repository);

  final ProductsRepository repository;

  Future<Either<Failure, Unit>> call(String id) {
    return repository.deleteProduct(id);
  }
}

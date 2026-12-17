import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../entities/product_entity.dart';
import '../repositories/products_repository.dart';

class UpdateProductParams {
  const UpdateProductParams({
    required this.id,
    required this.name,
    this.description,
    required this.price,
    required this.quantity,
    required this.categoryId,
  });

  final String id;
  final String name;
  final String? description;
  final num price;
  final int quantity;
  final String categoryId;
}

class UpdateProduct {
  const UpdateProduct(this.repository);

  final ProductsRepository repository;

  Future<Either<Failure, ProductEntity>> call(UpdateProductParams params) {
    return repository.updateProduct(
      id: params.id,
      name: params.name,
      description: params.description,
      price: params.price,
      quantity: params.quantity,
      categoryId: params.categoryId,
    );
  }
}

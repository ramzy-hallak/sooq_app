import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../entities/product_entity.dart';
import '../repositories/products_repository.dart';

class CreateProductParams {
  const CreateProductParams({
    required this.name,
    this.description,
    required this.price,
    required this.quantity,
    required this.categoryId,
  });

  final String name;
  final String? description;
  final num price;
  final int quantity;
  final String categoryId;
}

class CreateProduct {
  const CreateProduct(this.repository);

  final ProductsRepository repository;

  Future<Either<Failure, ProductEntity>> call(CreateProductParams params) {
    return repository.createProduct(
      name: params.name,
      description: params.description,
      price: params.price,
      quantity: params.quantity,
      categoryId: params.categoryId,
    );
  }
}

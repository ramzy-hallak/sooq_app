import 'package:sooq_app/core/error/failures.dart';
import 'package:sooq_app/features/products/domain/entities/product_entity.dart';

sealed class ProductDetailsState {
  const ProductDetailsState();
}

final class ProductDetailsInitial extends ProductDetailsState {
  const ProductDetailsInitial();
}

final class ProductDetailsLoading extends ProductDetailsState {
  const ProductDetailsLoading();
}

final class ProductDetailsLoaded extends ProductDetailsState {
  const ProductDetailsLoaded(this.product);

  final ProductEntity product;
}

final class ProductDetailsNotFound extends ProductDetailsState {
  const ProductDetailsNotFound({this.message = 'المنتج غير موجود'});

  final String message;
}

final class ProductDetailsError extends ProductDetailsState {
  const ProductDetailsError(this.failure);

  final Failure failure;

  String get message => failure.message;
}

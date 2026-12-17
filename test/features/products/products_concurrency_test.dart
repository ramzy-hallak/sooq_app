import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:sooq_app/core/error/failures.dart';
import 'package:sooq_app/features/products/domain/entities/product_entity.dart';
import 'package:sooq_app/features/products/domain/repositories/products_repository.dart';
import 'package:sooq_app/features/products/domain/usecases/create_product.dart';
import 'package:sooq_app/features/products/domain/usecases/get_products.dart';
import 'package:sooq_app/features/products/domain/usecases/update_product.dart';
import 'package:sooq_app/features/products/presentation/cubit/product_form_cubit.dart';
import 'package:sooq_app/features/products/presentation/cubit/product_form_state.dart';
import 'package:sooq_app/features/products/presentation/cubit/products_cubit.dart';

class _DeferredProductsRepository implements ProductsRepository {
  final requests = <Completer<Either<Failure, ProductsPage>>>[];
  final createCompleter = Completer<Either<Failure, ProductEntity>>();
  var createCalls = 0;

  @override
  Future<Either<Failure, ProductsPage>> getProducts({
    int page = 1,
    int limit = 10,
    String? search,
    String? categoryId,
    num? minPrice,
    num? maxPrice,
  }) {
    final request = Completer<Either<Failure, ProductsPage>>();
    requests.add(request);
    return request.future;
  }

  @override
  Future<Either<Failure, ProductEntity>> createProduct({
    required String name,
    String? description,
    required num price,
    required int quantity,
    required String categoryId,
  }) {
    createCalls++;
    return createCompleter.future;
  }

  @override
  Future<Either<Failure, ProductEntity>> getProductById(String id) =>
      throw UnimplementedError();

  @override
  Future<Either<Failure, ProductEntity>> updateProduct({
    required String id,
    required String name,
    String? description,
    required num price,
    required int quantity,
    required String categoryId,
  }) => throw UnimplementedError();

  @override
  Future<Either<Failure, Unit>> deleteProduct(String id) =>
      throw UnimplementedError();
}

ProductsPage _page(String id, String name) => ProductsPage(
  items: [ProductEntity(id: id, name: name, price: '10', quantity: 1)],
  pagination: const {'page': 1, 'limit': 10, 'total': 1, 'totalPages': 1},
);

void main() {
  test('a late response cannot replace the latest product search', () async {
    final repository = _DeferredProductsRepository();
    final cubit = ProductsCubit(getProducts: GetProducts(repository));
    addTearDown(cubit.close);

    final oldSearch = cubit.searchProducts('old query');
    final latestSearch = cubit.searchProducts('latest query');

    repository.requests[1].complete(Right(_page('latest', 'Latest result')));
    await latestSearch;
    repository.requests[0].complete(Right(_page('old', 'Stale result')));
    await oldSearch;

    expect(cubit.state.searchQuery, 'latest query');
    expect(cubit.state.products.single.id, 'latest');
    expect(cubit.state.products.single.name, 'Latest result');
  });

  test(
    'submitting a product form twice while pending sends one request',
    () async {
      final repository = _DeferredProductsRepository();
      final cubit = ProductFormCubit(
        createProduct: CreateProduct(repository),
        updateProduct: UpdateProduct(repository),
      );
      addTearDown(cubit.close);

      final firstSubmit = cubit.submit(
        name: 'Test product',
        price: 12,
        quantity: 2,
        categoryId: 'category-1',
      );
      final duplicateSubmit = cubit.submit(
        name: 'Test product',
        price: 12,
        quantity: 2,
        categoryId: 'category-1',
      );

      expect(repository.createCalls, 1);
      expect(cubit.state, isA<ProductFormSubmitting>());

      repository.createCompleter.complete(
        const Right(
          ProductEntity(
            id: 'product-1',
            name: 'Test product',
            price: '12',
            quantity: 2,
            categoryId: 'category-1',
          ),
        ),
      );
      await Future.wait([firstSubmit, duplicateSubmit]);

      expect(repository.createCalls, 1);
      expect(cubit.state, isA<ProductFormSuccess>());
    },
  );
}

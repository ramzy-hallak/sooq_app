import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:sooq_app/core/error/failures.dart';
import 'package:sooq_app/features/products/domain/entities/product_entity.dart';
import 'package:sooq_app/features/products/domain/repositories/products_repository.dart';
import 'package:sooq_app/features/products/domain/usecases/get_products.dart';
import 'package:sooq_app/features/products/presentation/cubit/products_cubit.dart';

class _ProductsRepository implements ProductsRepository {
  _ProductsRepository(this.responses);

  final List<ProductsPage> responses;
  final requests = <GetProductsParams>[];

  @override
  Future<Either<Failure, ProductsPage>> getProducts({
    int page = 1,
    int limit = 10,
    String? search,
    String? categoryId,
    num? minPrice,
    num? maxPrice,
  }) async {
    requests.add(
      GetProductsParams(
        page: page,
        limit: limit,
        search: search,
        categoryId: categoryId,
        minPrice: minPrice,
        maxPrice: maxPrice,
      ),
    );
    return Right(responses.removeAt(0));
  }

  @override
  Future<Either<Failure, ProductEntity>> getProductById(String id) =>
      throw UnimplementedError();

  @override
  Future<Either<Failure, ProductEntity>> createProduct({
    required String name,
    String? description,
    required num price,
    required int quantity,
    required String categoryId,
  }) => throw UnimplementedError();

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

ProductsPage _page({
  required int page,
  required int totalPages,
  required List<ProductEntity> items,
}) {
  return ProductsPage(
    items: items,
    pagination: <String, dynamic>{
      'page': page,
      'limit': 10,
      'total': items.length,
      'totalPages': totalPages,
    },
  );
}

void main() {
  test('refresh after deletion preserves the query and moves back from an empty page', () async {
    final repository = _ProductsRepository([
      _page(
        page: 1,
        totalPages: 2,
        items: const [
          ProductEntity(
            id: 'search-result',
            name: 'Search result',
            price: '10',
            quantity: 1,
          ),
        ],
      ),
      _page(
        page: 1,
        totalPages: 2,
        items: const [
          ProductEntity(
            id: 'page-1',
            name: 'Page one',
            price: '10',
            quantity: 1,
          ),
        ],
      ),
      _page(
        page: 2,
        totalPages: 2,
        items: const [
          ProductEntity(
            id: 'page-2',
            name: 'Page two',
            price: '20',
            quantity: 1,
          ),
        ],
      ),
      _page(page: 2, totalPages: 1, items: const []),
      _page(
        page: 1,
        totalPages: 1,
        items: const [
          ProductEntity(
            id: 'page-1',
            name: 'Page one',
            price: '10',
            quantity: 1,
          ),
        ],
      ),
    ]);
    final cubit = ProductsCubit(getProducts: GetProducts(repository));
    addTearDown(cubit.close);

    await cubit.searchProducts('laptop');
    await cubit.applyFilters(
      categoryId: 'category-id',
      minPrice: 10,
      maxPrice: 50,
    );
    await cubit.loadProducts(page: 2);
    await cubit.refreshAfterMutation();

    expect(cubit.state.page, 1);
    expect(cubit.state.products.single.id, 'page-1');
    expect(repository.requests.map((request) => request.page), [1, 1, 2, 2, 1]);
    for (final request in repository.requests) {
      expect(request.search, 'laptop');
    }
    for (final request in repository.requests.skip(1)) {
      expect(request.categoryId, 'category-id');
      expect(request.minPrice, 10);
      expect(request.maxPrice, 50);
    }
  });
}

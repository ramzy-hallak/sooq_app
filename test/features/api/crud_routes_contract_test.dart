import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sooq_app/core/network/dio_client.dart';
import 'package:sooq_app/features/categories/data/datasources/categories_remote_data_source.dart';
import 'package:sooq_app/features/categories/data/repositories/categories_repository_impl.dart';
import 'package:sooq_app/features/products/data/datasources/products_remote_data_source.dart';
import 'package:sooq_app/features/products/data/repositories/products_repository_impl.dart';

void main() {
  test(
    'all ten category and product routes use the expected HTTP methods',
    () async {
      final requests = <RequestOptions>[];
      final dio = Dio(
        BaseOptions(baseUrl: 'https://test-frontend-student.vercel.app'),
      );
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            requests.add(options);
            final responseData = switch ('${options.method} ${options.path}') {
              'GET /api/categories' => {
                'success': true,
                'data': [_category],
              },
              'GET /api/categories/category-1' ||
              'POST /api/categories' ||
              'PUT /api/categories/category-1' => {
                'success': true,
                'data': _category,
              },
              'DELETE /api/categories/category-1' => {
                'success': true,
                'data': null,
              },
              'GET /api/products' => {
                'success': true,
                'data': {
                  'items': [_product],
                  'pagination': {
                    'page': 1,
                    'limit': 10,
                    'totalItems': 1,
                    'totalPages': 1,
                  },
                },
              },
              'GET /api/products/product-1' ||
              'POST /api/products' ||
              'PUT /api/products/product-1' => {
                'success': true,
                'data': _product,
              },
              'DELETE /api/products/product-1' => {
                'success': true,
                'data': null,
              },
              _ => throw StateError(
                'Unexpected route: ${options.method} ${options.path}',
              ),
            };
            handler.resolve(
              Response<dynamic>(
                requestOptions: options,
                statusCode: 200,
                data: responseData,
              ),
            );
          },
        ),
      );

      final categories = CategoriesRepositoryImpl(
        remoteDataSource: CategoriesRemoteDataSource(
          dioClient: DioClient(dio: dio),
        ),
      );
      final products = ProductsRepositoryImpl(
        remoteDataSource: ProductsRemoteDataSource(
          dioClient: DioClient(dio: dio),
        ),
      );

      expect((await categories.getCategories()).isRight(), isTrue);
      expect(
        (await categories.getCategoryById('category-1')).isRight(),
        isTrue,
      );
      expect(
        (await categories.createCategory(
          name: 'Books',
          description: 'Reading',
        )).isRight(),
        isTrue,
      );
      expect(
        (await categories.updateCategory(
          id: 'category-1',
          name: 'Books',
          description: 'Reading',
        )).isRight(),
        isTrue,
      );
      expect((await categories.deleteCategory('category-1')).isRight(), isTrue);

      expect((await products.getProducts()).isRight(), isTrue);
      expect((await products.getProductById('product-1')).isRight(), isTrue);
      expect(
        (await products.createProduct(
          name: 'Flutter Book',
          price: 20,
          quantity: 3,
          categoryId: 'category-1',
        )).isRight(),
        isTrue,
      );
      expect(
        (await products.updateProduct(
          id: 'product-1',
          name: 'Flutter Book',
          price: 20,
          quantity: 3,
          categoryId: 'category-1',
        )).isRight(),
        isTrue,
      );
      expect((await products.deleteProduct('product-1')).isRight(), isTrue);

      expect(
        requests.map((request) => '${request.method} ${request.path}').toList(),
        [
          'GET /api/categories',
          'GET /api/categories/category-1',
          'POST /api/categories',
          'PUT /api/categories/category-1',
          'DELETE /api/categories/category-1',
          'GET /api/products',
          'GET /api/products/product-1',
          'POST /api/products',
          'PUT /api/products/product-1',
          'DELETE /api/products/product-1',
        ],
      );
      expect((requests[2].data as Map<String, dynamic>)['name'], 'Books');
      expect(
        (requests[7].data as Map<String, dynamic>)['categoryId'],
        'category-1',
      );

      dio.close();
    },
  );
}

const _category = {
  'id': 'category-1',
  'name': 'Books',
  'description': 'Reading',
};

const _product = {
  'id': 'product-1',
  'name': 'Flutter Book',
  'description': 'Testing Flutter',
  'price': '20',
  'quantity': 3,
  'categoryId': 'category-1',
};

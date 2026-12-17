import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:sooq_app/core/error/api_error_mapper.dart';
import 'package:sooq_app/core/error/failures.dart';
import 'package:sooq_app/core/network/dio_client.dart';
import 'package:sooq_app/features/products/data/datasources/products_remote_data_source.dart';
import 'package:sooq_app/features/products/data/models/product_model.dart';
import 'package:sooq_app/features/products/data/repositories/products_repository_impl.dart';
import 'package:sooq_app/features/products/domain/repositories/products_repository.dart';

typedef JsonMap = Map<String, dynamic>;

class _FakeProductsRemoteDataSource extends ProductsRemoteDataSource {
  _FakeProductsRemoteDataSource({this.pageResult, this.errorToThrow})
    : super(dioClient: DioClient());

  final PaginatedProductsPayload? pageResult;
  final Object? errorToThrow;

  @override
  Future<PaginatedProductsPayload> fetchProducts({
    int page = 1,
    int limit = 10,
    String? search,
    String? categoryId,
    num? minPrice,
    num? maxPrice,
    CancelToken? cancelToken,
  }) async {
    if (errorToThrow != null) {
      throw errorToThrow!;
    }
    return pageResult!;
  }
}

void main() {
  group('ProductModel JSON & Write Payload', () {
    test('parses full JSON with string price, categoryId, and ISO dates', () {
      final json = <String, dynamic>{
        'id': '550e8400-e29b-41d4-a716-446655440000',
        'name': 'قماش صيني',
        'description': 'نخب أول',
        'price': '2000',
        'quantity': 10,
        'categoryId': 'cat-uuid-1',
        'category': <String, dynamic>{'id': 'cat-uuid-1', 'name': 'أقمشة'},
        'createdAt': '2026-05-01T10:00:00.000Z',
        'updatedAt': '2026-05-02T12:30:00.000Z',
      };

      final ProductModel model = ProductModel.fromJson(json);

      expect(model.id, '550e8400-e29b-41d4-a716-446655440000');
      expect(model.name, 'قماش صيني');
      expect(model.description, 'نخب أول');
      expect(model.price, '2000');
      expect(model.quantity, 10);
      expect(model.categoryId, 'cat-uuid-1');
      expect(model.createdAt, isNotNull);
      expect(model.updatedAt, isNotNull);

      final writeJson = model.toWriteJson();
      expect(writeJson['price'], isA<num>());
      expect(writeJson['price'], 2000);
      expect(writeJson['quantity'], 10);
    });

    test(
      'handles null description, zero quantity, and decimal string price',
      () {
        final json = <String, dynamic>{
          'id': 'prod-zero-qty',
          'name': 'منتج بدون وصف',
          'description': null,
          'price': '49.75',
          'quantity': 0,
          'categoryId': 'cat-uuid-2',
        };

        final ProductModel model = ProductModel.fromJson(json);

        expect(model.description, isNull);
        expect(model.quantity, 0);
        expect(model.price, '49.75');

        final writeJson = model.toWriteJson();
        expect(writeJson['price'], 49.75);
        expect(writeJson['quantity'], 0);
        expect(writeJson.containsKey('description'), isFalse);
      },
    );
  });

  group('ProductsRepositoryImpl with Fake RemoteDataSource', () {
    test('returns Right(ProductsPage) from items and pagination', () async {
      final fakeDataSource = _FakeProductsRemoteDataSource(
        pageResult: const PaginatedProductsPayload(
          items: <JsonMap>[
            <String, dynamic>{
              'id': 'p-1',
              'name': 'منتج أول',
              'description': null,
              'price': '2000',
              'quantity': 0,
              'categoryId': 'c-1',
            },
          ],
          page: 1,
          limit: 10,
          totalItems: 1,
          totalPages: 1,
        ),
      );

      final ProductsRepository repository = ProductsRepositoryImpl(
        remoteDataSource: fakeDataSource,
      );

      final Either<Failure, ProductsPage> result = await repository.getProducts(
        page: 1,
        limit: 10,
      );

      expect(result.isRight(), isTrue);
      result.fold(
        (failure) => fail('Expected Right, got Failure: ${failure.message}'),
        (page) {
          expect(page.items.length, 1);
          expect(page.items.first.price, '2000');
          expect(page.items.first.quantity, 0);
          expect(page.pagination['page'], 1);
          expect(page.pagination['total'], 1);
        },
      );
    });

    test(
      'maps 400 validation envelope and 404 to Failure without network',
      () async {
        final dioError400 = DioException(
          requestOptions: RequestOptions(path: '/api/products'),
          response: Response<dynamic>(
            requestOptions: RequestOptions(path: '/api/products'),
            statusCode: 400,
            data: <String, dynamic>{
              'success': false,
              'message': 'Validation failed',
              'errors': <dynamic>[
                <String, dynamic>{'path': 'name', 'message': 'الاسم مطلوب'},
              ],
              'stack': 'ignored-stack-trace',
            },
          ),
          type: DioExceptionType.badResponse,
        );

        final Failure failure400 = ApiErrorMapper.fromDioException(dioError400);
        expect(failure400, isA<ValidationFailure>());
        expect(failure400.message, contains('الاسم مطلوب'));
        expect(failure400.message, isNot(contains('ignored-stack-trace')));

        final repo404 = ProductsRepositoryImpl(
          remoteDataSource: _FakeProductsRemoteDataSource(
            errorToThrow: DioException(
              requestOptions: RequestOptions(path: '/api/products/missing-id'),
              response: Response<dynamic>(
                requestOptions: RequestOptions(
                  path: '/api/products/missing-id',
                ),
                statusCode: 404,
                data: <String, dynamic>{
                  'success': false,
                  'message': 'غير موجود',
                },
              ),
              type: DioExceptionType.badResponse,
            ),
          ),
        );

        final Either<Failure, ProductsPage> result404 = await repo404
            .getProducts();
        expect(result404.isLeft(), isTrue);
        result404.fold(
          (failure) => expect(failure, isA<NotFoundFailure>()),
          (_) => fail('Expected Left(NotFoundFailure)'),
        );
      },
    );

    test('maps an unavailable connection to NetworkFailure', () async {
      final repository = ProductsRepositoryImpl(
        remoteDataSource: _FakeProductsRemoteDataSource(
          errorToThrow: DioException(
            requestOptions: RequestOptions(path: '/api/products'),
            type: DioExceptionType.connectionError,
          ),
        ),
      );

      final result = await repository.getProducts();

      expect(result.isLeft(), isTrue);
      result.fold(
        (failure) => expect(failure, isA<NetworkFailure>()),
        (_) => fail('Expected Left(NetworkFailure)'),
      );
    });
  });
}

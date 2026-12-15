import 'package:dio/dio.dart';

import '../../../../core/network/api_envelope.dart';
import '../../../../core/network/dio_client.dart';

typedef JsonMap = Map<String, dynamic>;

class ProductsPageResult {
  const ProductsPageResult({
    required this.items,
    required this.pagination,
  });

  final List<JsonMap> items;
  final JsonMap pagination;
}

class ProductsRemoteDataSource {
  Future<JsonMap> fetchProductById(
  String id, {
  CancelToken? cancelToken,
}) async {
  final response = await dioClient.dio.get<dynamic>(
    '/api/products/$id',
    cancelToken: cancelToken,
  );

  final data = unwrapData(response.data);
  if (data is! JsonMap) {
    throw const FormatException('Expected product details object');
  }
  return data;
}
  const ProductsRemoteDataSource({required this.dioClient});

  final DioClient dioClient;

  Future<ProductsPageResult> fetchProducts({
    int page = 1,
    int limit = 10,
    String? search,
    String? categoryId,
    CancelToken? cancelToken,
  }) async {
    final queryParameters = <String, dynamic>{
      'page': page,
      'limit': limit,
      if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
      if (categoryId != null && categoryId.trim().isNotEmpty)
        'categoryId': categoryId.trim(),
    };

    final response = await dioClient.dio.get<dynamic>(
      '/api/products',
      queryParameters: queryParameters,
      cancelToken: cancelToken,
    );

    final data = unwrapData(response.data);
    if (data is! JsonMap) {
      throw const FormatException('Expected products data object');
    }

    final rawItems = data['items'];
    if (rawItems is! List) {
      throw const FormatException('Expected data.items to be a list');
    }

    final items = rawItems.whereType<JsonMap>().toList(growable: false);

    final rawPagination = data['pagination'];
    final pagination = rawPagination is JsonMap ? rawPagination : <String, dynamic>{};

    return ProductsPageResult(
      items: items,
      pagination: pagination,
    );
  }
}
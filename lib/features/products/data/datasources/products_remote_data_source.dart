import 'package:dio/dio.dart';

import '../../../../core/network/api_envelope.dart';
import '../../../../core/network/dio_client.dart';

class PaginatedProductsPayload {
  const PaginatedProductsPayload({
    required this.items,
    required this.page,
    required this.limit,
    this.totalPages,
    this.totalItems,
  });

  final List<Map<String, dynamic>> items;
  final int page;
  final int limit;
  final int? totalPages;
  final int? totalItems;
}

class ProductsRemoteDataSource {
  const ProductsRemoteDataSource({required this.dioClient});

  final DioClient dioClient;

  Future<PaginatedProductsPayload> fetchProducts({
    int page = 1,
    int limit = 10,
    CancelToken? cancelToken,
  }) async {
    final res = await dioClient.dio.get<dynamic>(
      '/api/products',
      queryParameters: <String, dynamic>{'page': page, 'limit': limit},
      cancelToken: cancelToken,
    );
    final data = unwrapData(res.data);

    if (data is Map<String, dynamic>) {
      final rawItems = data['items'];
      if (rawItems is! List) {
        throw const FormatException('Expected data.items to be a list');
      }
      final items = rawItems.whereType<Map<String, dynamic>>().toList();
      final p = data['pagination'];
      return PaginatedProductsPayload(
        items: items,
        page: (p is Map<String, dynamic> ? _toInt(p['page']) : null) ?? page,
        limit: (p is Map<String, dynamic> ? _toInt(p['limit']) : null) ?? limit,
        totalPages: p is Map<String, dynamic>
            ? _toInt(p['totalPages'] ?? p['total_pages'])
            : null,
        totalItems: p is Map<String, dynamic>
            ? _toInt(p['totalItems'] ?? p['total_items'] ?? p['total'])
            : null,
      );
    }

    if (data is List) {
      return PaginatedProductsPayload(
        items: data.whereType<Map<String, dynamic>>().toList(),
        page: page,
        limit: limit,
      );
    }

    throw const FormatException('Expected paginated products data');
  }

  Future<Map<String, dynamic>> fetchProduct(
    String id, {
    CancelToken? cancelToken,
  }) async {
    final res = await dioClient.dio.get<dynamic>(
      '/api/products/$id',
      cancelToken: cancelToken,
    );
    final data = unwrapData(res.data);
    if (data is! Map<String, dynamic>) {
      throw const FormatException('Expected a product object');
    }
    final nested = data['product'] ?? data['item'];
    if (nested is Map<String, dynamic> && !data.containsKey('name')) {
      return nested;
    }
    return data;
  }

  static int? _toInt(dynamic v) {
    if (v == null) return null;
    if (v is int) return v;
    if (v is num) return v.toInt();
    return int.tryParse(v.toString().trim());
  }
}
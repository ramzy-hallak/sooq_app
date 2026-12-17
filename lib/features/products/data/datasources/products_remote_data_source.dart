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
    String? search,
    String? categoryId,
    num? minPrice,
    num? maxPrice,
    CancelToken? cancelToken,
  }) async {
    final safeLimit = limit.clamp(1, 100);
    final queryParameters = <String, dynamic>{
      'page': page < 1 ? 1 : page,
      'limit': safeLimit,
    };

    final trimmedSearch = search?.trim();
    if (trimmedSearch != null && trimmedSearch.isNotEmpty) {
      queryParameters['search'] = trimmedSearch;
    }

    final trimmedCategoryId = categoryId?.trim();
    if (trimmedCategoryId != null && trimmedCategoryId.isNotEmpty) {
      queryParameters['categoryId'] = trimmedCategoryId;
    }

    if (minPrice != null) {
      queryParameters['minPrice'] = minPrice;
    }

    if (maxPrice != null) {
      queryParameters['maxPrice'] = maxPrice;
    }

    final res = await dioClient.dio.get<dynamic>(
      '/api/products',
      queryParameters: queryParameters,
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
        limit:
            (p is Map<String, dynamic> ? _toInt(p['limit']) : null) ??
            safeLimit,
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
        limit: safeLimit,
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

  Future<Map<String, dynamic>> createProduct({
    required String name,
    String? description,
    required num price,
    required int quantity,
    required String categoryId,
  }) async {
    final body = <String, dynamic>{
      'name': name.trim(),
      'price': price,
      'quantity': quantity,
      'categoryId': categoryId.trim(),
    };
    final trimmedDescription = description?.trim();
    if (trimmedDescription != null && trimmedDescription.isNotEmpty) {
      body['description'] = trimmedDescription;
    }

    final res = await dioClient.dio.post<dynamic>('/api/products', data: body);
    final data = unwrapData(res.data);
    if (data is! Map<String, dynamic>) {
      throw const FormatException('Expected created product object');
    }
    final nested = data['product'] ?? data['item'];
    if (nested is Map<String, dynamic> && !data.containsKey('name')) {
      return nested;
    }
    return data;
  }

  Future<Map<String, dynamic>> updateProduct({
    required String id,
    required String name,
    String? description,
    required num price,
    required int quantity,
    required String categoryId,
  }) async {
    final trimmedDescription = description?.trim();
    final body = <String, dynamic>{
      'name': name.trim(),
      'description': (trimmedDescription == null || trimmedDescription.isEmpty)
          ? null
          : trimmedDescription,
      'price': price,
      'quantity': quantity,
      'categoryId': categoryId.trim(),
    };

    final res = await dioClient.dio.put<dynamic>(
      '/api/products/$id',
      data: body,
    );
    final data = unwrapData(res.data);
    if (data is! Map<String, dynamic>) {
      throw const FormatException('Expected updated product object');
    }
    final nested = data['product'] ?? data['item'];
    if (nested is Map<String, dynamic> && !data.containsKey('name')) {
      return nested;
    }
    return data;
  }

  Future<void> deleteProduct(String id) async {
    await dioClient.dio.delete<dynamic>('/api/products/$id');
  }

  static int? _toInt(dynamic v) {
    if (v == null) return null;
    if (v is int) return v;
    if (v is num) return v.toInt();
    return int.tryParse(v.toString().trim());
  }
}

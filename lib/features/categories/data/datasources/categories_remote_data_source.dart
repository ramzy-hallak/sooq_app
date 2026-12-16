import 'package:dio/dio.dart';

import '../../../../core/network/api_envelope.dart';
import '../../../../core/network/dio_client.dart';

class CategoriesRemoteDataSource {
  CategoriesRemoteDataSource({required this.dioClient});

  final DioClient dioClient;

  Future<List<Map<String, dynamic>>> fetchCategories({
    CancelToken? cancelToken,
  }) async {
    final response = await dioClient.dio.get<dynamic>(
      '/api/categories',
      cancelToken: cancelToken,
    );
    final data = unwrapData(response.data);
    if (data is! List) {
      throw const FormatException('Expected a list of categories');
    }
    return data.cast<Map<String, dynamic>>().toList(growable: false);
  }

  Future<Map<String, dynamic>> fetchCategory(
    String id, {
    CancelToken? cancelToken,
  }) async {
    final response = await dioClient.dio.get<dynamic>(
      '/api/categories/$id',
      cancelToken: cancelToken,
    );
    final data = unwrapData(response.data);
    if (data is! Map<String, dynamic>) {
      throw const FormatException('Expected a category object');
    }
    return data;
  }

  Future<Map<String, dynamic>> createCategory(
    Map<String, dynamic> payload, {
    CancelToken? cancelToken,
  }) async {
    final response = await dioClient.dio.post<dynamic>(
      '/api/categories',
      data: payload,
      cancelToken: cancelToken,
    );
    final data = unwrapData(response.data);
    if (data is! Map<String, dynamic>) {
      throw const FormatException('Expected a created category object');
    }
    return data;
  }

  Future<Map<String, dynamic>> updateCategory(
    String id,
    Map<String, dynamic> payload, {
    CancelToken? cancelToken,
  }) async {
    final response = await dioClient.dio.put<dynamic>(
      '/api/categories/$id',
      data: payload,
      cancelToken: cancelToken,
    );
    final data = unwrapData(response.data);
    if (data is! Map<String, dynamic>) {
      throw const FormatException('Expected an updated category object');
    }
    return data;
  }

  Future<void> deleteCategory(
    String id, {
    CancelToken? cancelToken,
  }) async {
    await dioClient.dio.delete<dynamic>(
      '/api/categories/$id',
      cancelToken: cancelToken,
    );
  }
}
import 'package:dio/dio.dart';
import '../../../../core/network/dio_client.dart';

class CategoriesRemoteDataSource {
  const CategoriesRemoteDataSource({required this.dioClient});

  final DioClient dioClient;

  Future<List<Map<String, dynamic>>> fetchCategories({
    CancelToken? cancelToken,
  }) async {
    final response = await dioClient.dio.get<dynamic>(
      '/api/categories',
      cancelToken: cancelToken,
    );
    final data = response.data;
    final rawList = data is List
        ? data
        : (data is Map<String, dynamic> && data['data'] is List
            ? data['data'] as List
            : <dynamic>[]);

    return rawList
        .whereType<Map<String, dynamic>>()
        .toList(growable: false);
  }
}
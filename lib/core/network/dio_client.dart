import 'package:dio/dio.dart';

import 'api_config.dart';

class DioClient {
  DioClient({Dio? dio})
    : dio =
          dio ??
          Dio(
            BaseOptions(
              baseUrl: ApiConfig.baseUrl,
              connectTimeout: ApiConfig.connectTimeout,
              sendTimeout: ApiConfig.receiveTimeout,
              receiveTimeout: ApiConfig.receiveTimeout,
              contentType: Headers.jsonContentType,
              headers: {'Accept': Headers.jsonContentType},
            ),
          );

  final Dio dio;

  CancelToken createCancelToken() => CancelToken();
}

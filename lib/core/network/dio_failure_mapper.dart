import 'package:dio/dio.dart';

import '../error/failures.dart';

/// Converts a [DioException] to a [Failure] with a safe user message.
Failure mapDioException(DioException e) {
  return switch (e.type) {
    DioExceptionType.cancel => const CancelledFailure('تم إلغاء الطلب'),
    DioExceptionType.connectionTimeout ||
    DioExceptionType.sendTimeout ||
    DioExceptionType.receiveTimeout => const NetworkFailure(
      'انتهت مهلة الاتصال، حاول مرة أخرى',
    ),
    DioExceptionType.connectionError => const NetworkFailure(
      'تعذر الاتصال بالخادم، تحقق من الإنترنت',
    ),
    DioExceptionType.badResponse => _mapResponse(e.response),
    _ => const ServerFailure('حدث خطأ غير متوقع'),
  };
}

Failure _mapResponse(Response<dynamic>? response) {
  return switch (response?.statusCode) {
    400 => ValidationFailure(
      'تحقق من البيانات المدخلة',
      fieldErrors: _fieldErrors(response?.data),
    ),
    404 => const NotFoundFailure('السجل غير موجود'),
    _ => const ServerFailure('حدث خطأ في الخادم، حاول لاحقاً'),
  };
}

/// `errors` may be a list, an object or null. Only lists carry field errors.
Map<String, String> _fieldErrors(Object? body) {
  if (body is! Map) return const {};
  final errors = body['errors'];
  if (errors is! List) return const {};

  return {
    for (final item in errors.whereType<Map>())
      if (item['path'] != null && item['message'] != null)
        _pathName(item['path'] as Object): item['message'].toString(),
  };
}

String _pathName(Object path) =>
    path is List ? path.join('.') : path.toString();

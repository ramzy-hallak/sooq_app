import 'package:dio/dio.dart';

import 'failures.dart';

class ApiErrorMapper {
  const ApiErrorMapper._();

  static Failure fromDioException(DioException error) {
    if (error.type == DioExceptionType.cancel) {
      return const CancelledFailure('تم إلغاء الطلب.');
    }

    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.sendTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        error.type == DioExceptionType.connectionError) {
      return const NetworkFailure(
        'تعذر الاتصال بالخادم. تحقق من اتصال الإنترنت أو أعد المحاولة.',
      );
    }

    final response = error.response;
    final statusCode = response?.statusCode;
    final data = response?.data;

    final safeEnvelopeMessage = _extractSafeMessage(data);

    if (statusCode == 400) {
      final fieldErrors = _extractFieldErrors(data);
      final summary = fieldErrors.isNotEmpty
          ? fieldErrors.values.join(' - ')
          : (safeEnvelopeMessage ?? 'البيانات المدخلة غير صالحة.');
      return ValidationFailure(summary, fieldErrors: fieldErrors);
    }

    if (statusCode == 404) {
      return NotFoundFailure(
        safeEnvelopeMessage ?? 'العنصر المطلوب غير موجود.',
      );
    }

    if (statusCode != null && statusCode >= 500) {
      return const ServerFailure('حدث خطأ في الخادم. يرجى المحاولة لاحقاً.');
    }

    if (error.type == DioExceptionType.unknown) {
      return const NetworkFailure('تعذر إتمام الطلب بسبب مشكلة في الاتصال.');
    }

    return ServerFailure(
      safeEnvelopeMessage ?? 'حدث خطأ غير متوقع أثناء معالجة الطلب.',
    );
  }

  static Failure fromException(Object error) {
    if (error is DioException) {
      return fromDioException(error);
    }
    if (error is Failure) {
      return error;
    }
    return const ServerFailure('حدث خطأ غير متوقع.');
  }

  static String? _extractSafeMessage(dynamic data) {
    if (data is! Map) {
      return null;
    }
    final rawMessage = data['message'];
    if (rawMessage is String && rawMessage.trim().isNotEmpty) {
      final trimmed = rawMessage.trim();
      // تجنب تسريب رسائل تقنية/تشخيصية خام
      if (_looksLikeDiagnostic(trimmed)) {
        return null;
      }
      return trimmed;
    }
    return null;
  }

  static Map<String, String> _extractFieldErrors(dynamic data) {
    if (data is! Map) {
      return const {};
    }

    final errors = data['errors'];
    if (errors == null) {
      return const {};
    }

    final result = <String, String>{};

    // الحالة 1: errors عبارة عن قائمة عناصر تحتوي على path و message
    if (errors is List) {
      for (final item in errors) {
        if (item is Map) {
          final path = item['path']?.toString().trim();
          final message = item['message']?.toString().trim();
          if (path != null &&
              path.isNotEmpty &&
              message != null &&
              message.isNotEmpty &&
              !_looksLikeDiagnostic(message)) {
            result[path] = message;
          }
        }
      }
      return result;
    }

    // الحالة 2: errors عبارة عن كائن (Map) مثل {"name": "مطلوب"} أو {"name": {"message": "..."}}
    if (errors is Map) {
      errors.forEach((key, value) {
        final field = key.toString().trim();
        if (field.isEmpty) {
          return;
        }
        if (value is String &&
            value.trim().isNotEmpty &&
            !_looksLikeDiagnostic(value)) {
          result[field] = value.trim();
        } else if (value is Map) {
          final msg = value['message']?.toString().trim();
          if (msg != null && msg.isNotEmpty && !_looksLikeDiagnostic(msg)) {
            result[field] = msg;
          }
        }
      });
    }

    return result;
  }

  static bool _looksLikeDiagnostic(String text) {
    final lower = text.toLowerCase();
    return lower.contains('stack') ||
        lower.contains('dioexception') ||
        lower.contains('type \'') ||
        lower.contains('package:');
  }
}

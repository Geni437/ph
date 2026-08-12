import 'package:dio/dio.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'failure.dart';

/// Translates raw exceptions from Dio/Supabase into a [Failure] so the
/// presentation layer never has to know about transport-level exception
/// types.
abstract final class ExceptionMapper {
  static Failure toFailure(Object error) {
    if (error is DioException) {
      return _fromDioException(error);
    }
    if (error is PostgrestException) {
      return Failure.server(message: error.message, statusCode: 500);
    }
    if (error is AuthException) {
      return Failure.server(message: error.message);
    }
    if (error is FunctionException) {
      return Failure.server(
        message: _messageFromFunctionExceptionDetails(error.details) ??
            error.reasonPhrase ??
            'Request failed.',
        statusCode: error.status,
      );
    }
    return Failure.unexpected(message: error.toString());
  }

  /// Every Edge Function in this project returns `{"error": "..."}` on
  /// failure (see `supabase/functions/_shared/response.ts`) — surface that
  /// message directly instead of a generic one.
  static String? _messageFromFunctionExceptionDetails(dynamic details) {
    if (details is Map && details['error'] is String) {
      return details['error'] as String;
    }
    return null;
  }

  static Failure _fromDioException(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.connectionError:
      case DioExceptionType.transformTimeout:
        return Failure.network(message: error.message);
      case DioExceptionType.badResponse:
        return Failure.server(
          message: error.message,
          statusCode: error.response?.statusCode,
        );
      case DioExceptionType.cancel:
      case DioExceptionType.badCertificate:
      case DioExceptionType.unknown:
        return Failure.unexpected(message: error.message);
    }
  }
}

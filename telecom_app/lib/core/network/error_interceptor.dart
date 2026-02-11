import 'dart:io';
import 'package:dio/dio.dart';
import 'package:telecom_app/core/errors/exceptions.dart';

class ErrorInterceptor extends Interceptor {
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    switch (err.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.connectionError:
        throw const NetworkException(message: 'Tempo de conexão esgotado.');

      case DioExceptionType.badResponse:
        final statusCode = err.response?.statusCode;
        final data = err.response?.data;
        String message = 'Erro no servidor.';

        if (data is Map<String, dynamic> && data.containsKey('message')) {
          message = data['message'] as String;
        }

        if (statusCode == 401) {
          throw UnauthorizedException(message: message);
        }

        throw ServerException(message: message, statusCode: statusCode);

      case DioExceptionType.cancel:
        break;

      case DioExceptionType.unknown:
        if (err.error is SocketException) {
          throw const NetworkException();
        }
        throw ServerException(
          message: err.message ?? 'Erro desconhecido.',
        );

      default:
        throw ServerException(
          message: err.message ?? 'Erro desconhecido.',
        );
    }

    handler.next(err);
  }
}

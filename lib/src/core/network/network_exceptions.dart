import 'package:dio/dio.dart';

class NetworkException implements Exception {
  final String message;
  final int? statusCode;

  NetworkException({required this.message, this.statusCode});

  factory NetworkException.fromDioException(DioException dioException) {
    String message = 'An unexpected network error occurred. Please try again.';
    int? statusCode = dioException.response?.statusCode;

    switch (dioException.type) {
      case DioExceptionType.connectionTimeout:
        message = 'Connection timed out. Please check your internet connection.';
        break;
      case DioExceptionType.sendTimeout:
        message = 'Send timeout in association with server. Please try again.';
        break;
      case DioExceptionType.receiveTimeout:
        message = 'Receive timeout in connection with server.';
        break;
      case DioExceptionType.badCertificate:
        message = 'Host certificate is invalid or untrusted.';
        break;
      case DioExceptionType.badResponse:
        message = _handleBadResponse(dioException.response);
        break;
      case DioExceptionType.cancel:
        message = 'Request to API server was cancelled.';
        break;
      case DioExceptionType.connectionError:
        message = 'No internet connection detected. Please check your network settings.';
        break;
      case DioExceptionType.unknown:
        if (dioException.error != null && dioException.error.toString().contains('SocketException')) {
          message = 'No internet connection. Please verify you are online.';
        } else {
          message = 'An unexpected connection error occurred. Please try again.';
        }
        break;
    }

    return NetworkException(message: message, statusCode: statusCode);
  }

  static String _handleBadResponse(Response? response) {
    if (response == null) return 'No response received from the server.';
    final int status = response.statusCode ?? 0;

    switch (status) {
      case 400:
        return 'Bad request. Please verify details and try again.';
      case 401:
        return 'Unauthorized. Access is denied due to invalid credentials.';
      case 403:
        return 'Forbidden. You do not have permissions to perform this operation.';
      case 404:
        return 'Requested resource not found. Please try again later.';
      case 500:
        return 'Internal server error occurred on the host side. Please try again later.';
      case 502:
        return 'Bad gateway. The server received an invalid response.';
      case 503:
        return 'Service unavailable. The server is temporarily offline.';
      default:
        return 'Received status code $status from server. Please try again.';
    }
  }

  @override
  String toString() => message;
}

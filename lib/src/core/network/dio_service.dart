import 'package:dio/dio.dart';
import 'package:ewire_machine_test/src/core/network/network_exceptions.dart';

class DioService {
  final Dio _dio;

  DioService(this._dio);

  /// Perform a GET request.
  Future<dynamic> get(
    String url, {
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      final response = await _dio.get(
        url,
        queryParameters: queryParameters,
        options: options,
      );
      return response.data;
    } on DioException catch (e) {
      throw NetworkException.fromDioException(e);
    } catch (e) {
      throw NetworkException(message: 'Unexpected error occurred: ${e.toString()}');
    }
  }

  /// Perform a POST request.
  Future<dynamic> post(
    String url, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      final response = await _dio.post(
        url,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
      return response.data;
    } on DioException catch (e) {
      throw NetworkException.fromDioException(e);
    } catch (e) {
      throw NetworkException(message: 'Unexpected error occurred: ${e.toString()}');
    }
  }
}

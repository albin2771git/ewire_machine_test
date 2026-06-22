import 'package:get_it/get_it.dart';
import 'package:dio/dio.dart';
import 'package:ewire_machine_test/src/core/network/dio_service.dart';

import 'package:ewire_machine_test/src/core/services/hive_service.dart';

final GetIt locator = GetIt.instance;

/// Sets up singletons and dependency injection configs via GetIt.
void setupLocator() {
  // Register Base Dio Instance with default timeouts configuration
  final dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
      sendTimeout: const Duration(seconds: 10),
    ),
  );

  // Add LogInterceptor to log request/response details
  dio.interceptors.add(
    LogInterceptor(
      request: true,
      requestHeader: true,
      requestBody: true,
      responseHeader: false,
      responseBody: true,
      error: true,
    ),
  );

  locator.registerLazySingleton<Dio>(() => dio);

  // Register network helper service
  locator.registerLazySingleton<DioService>(
    () => DioService(locator<Dio>()),
  );

  // Register local database service
  locator.registerLazySingleton<HiveService>(() => HiveService());
}

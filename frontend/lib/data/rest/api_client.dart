import 'package:dio/dio.dart';

import 'endpoints/auth_api.dart';

/// Skeleton HTTP client for future backend integration.
///
/// Currently exposes a configured [Dio] instance and an [AuthApi] stub.
/// When the backend is ready, JWT interceptors will be added here.
class ApiClient {
  ApiClient({Dio? dio}) : _dio = dio ?? _createDio();

  final Dio _dio;

  Dio get dio => _dio;

  AuthApi get auth => AuthApi(_dio);

  static Dio _createDio() {
    return Dio(BaseOptions(
      baseUrl: 'https://api.sensonova.example',
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
    ));
  }
}

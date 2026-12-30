import 'package:dio/dio.dart';

/// Backend auth endpoint stubs.
///
/// Implement remote calls once the backend contract is available.
class AuthApi {
  const AuthApi(this._dio);
  // ignore: unused_field
  final Dio _dio;

  Future<Response> login(String email, String password) async {
    throw UnimplementedError('Remote login not implemented yet');
  }

  Future<Response> register(String email, String password, String role) async {
    throw UnimplementedError('Remote register not implemented yet');
  }

  Future<Response> refreshToken(String refreshToken) async {
    throw UnimplementedError('Remote refresh not implemented yet');
  }
}

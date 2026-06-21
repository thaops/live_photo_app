import 'package:dio/dio.dart';
import '../../../core/api/api_constants.dart';

class AuthApi {
  const AuthApi(this._dio);
  final Dio _dio;

  Future<Map<String, dynamic>> register({
    required String username,
    required String email,
    required String password,
    required String displayName,
  }) async {
    final res = await _dio.post(ApiConstants.register, data: {
      'username': username,
      'email': email,
      'password': password,
      'displayName': displayName,
    });
    return res.data as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final res = await _dio.post(ApiConstants.login, data: {
      'email': email,
      'password': password,
    });
    return res.data as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> getMe() async {
    final res = await _dio.get(ApiConstants.usersMe);
    return res.data as Map<String, dynamic>;
  }
}

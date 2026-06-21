import 'package:dio/dio.dart';
import '../../../core/api/api_constants.dart';
import '../../auth/domain/auth_model.dart';

class ProfileApi {
  const ProfileApi(this._dio);
  final Dio _dio;

  Future<UserModel> getMe() async {
    final res = await _dio.get(ApiConstants.usersMe);
    return UserModel.fromJson(res.data['data'] as Map<String, dynamic>);
  }

  Future<UserModel> updateProfile({
    String? displayName,
    String? bio,
    String? avatarUrl,
  }) async {
    final res = await _dio.put(ApiConstants.usersMe, data: {
      'displayName': ?displayName,
      'bio': ?bio,
      'avatarUrl': ?avatarUrl,
    });
    return UserModel.fromJson(res.data['data'] as Map<String, dynamic>);
  }
}

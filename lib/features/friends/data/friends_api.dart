import 'package:dio/dio.dart';
import '../../../core/api/api_constants.dart';
import '../../auth/domain/auth_model.dart';

class FriendItem {
  const FriendItem({required this.id, required this.user, required this.status, required this.createdAt});
  final String id;
  final UserModel user;
  final String status;
  final DateTime createdAt;

  factory FriendItem.fromJson(Map<String, dynamic> json, String myId) {
    final requesterId = json['requesterId'] as String?;
    final userJson = (requesterId == myId ? json['receiver'] : json['requester']) as Map<String, dynamic>?
        ?? json['user'] as Map<String, dynamic>;
    return FriendItem(
      id: json['_id'] as String,
      user: UserModel.fromJson(userJson),
      status: json['status'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }
}

class FriendsApi {
  const FriendsApi(this._dio);
  final Dio _dio;

  Future<List<Map<String, dynamic>>> getFriends() async {
    final res = await _dio.get(ApiConstants.friends);
    return List<Map<String, dynamic>>.from(res.data['data'] as List);
  }

  Future<List<Map<String, dynamic>>> getRequests() async {
    final res = await _dio.get(ApiConstants.friendRequests);
    return List<Map<String, dynamic>>.from(res.data['data'] as List);
  }

  Future<void> sendRequest(String username) async {
    await _dio.post(ApiConstants.friendRequest, data: {'username': username});
  }

  Future<void> acceptRequest(String id) async {
    await _dio.post('/friends/accept/$id');
  }

  Future<void> removeFriend(String id) async {
    await _dio.delete('/friends/remove/$id');
  }

  Future<List<Map<String, dynamic>>> searchUsers(String q) async {
    final res = await _dio.get(ApiConstants.usersSearch, queryParameters: {'q': q});
    return List<Map<String, dynamic>>.from(res.data['data'] as List);
  }
}

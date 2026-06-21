import 'package:dio/dio.dart';
import '../../../core/api/api_constants.dart';
import '../domain/notif_model.dart';

class NotifApi {
  const NotifApi(this._dio);
  final Dio _dio;

  Future<List<NotifModel>> getNotifications({String? cursor}) async {
    final res = await _dio.get(ApiConstants.notifications, queryParameters: {
      'cursor': ?cursor,
    });
    return (res.data['data']['items'] as List)
        .map((e) => NotifModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<int> getUnreadCount() async {
    final res = await _dio.get(ApiConstants.notificationsUnreadCount);
    return res.data['data']['count'] as int;
  }

  Future<void> markRead(String id) async {
    await _dio.post('/notifications/read/$id');
  }

  Future<void> markAllRead() async {
    await _dio.post(ApiConstants.notificationsReadAll);
  }
}

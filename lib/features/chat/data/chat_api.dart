import 'package:dio/dio.dart';
import '../domain/chat_model.dart';

class ChatApi {
  const ChatApi(this._dio);
  final Dio _dio;

  Future<List<Conversation>> getConversations() async {
    final res = await _dio.get('/chat/conversations');
    return (res.data['data'] as List)
        .map((e) => Conversation.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<Map<String, dynamic>> getMessages(String userId, {String? cursor}) async {
    final res = await _dio.get('/chat/$userId/messages', queryParameters: {
      'cursor': ?cursor,
    });
    return res.data['data'] as Map<String, dynamic>;
  }

  Future<ChatMessage> sendMessage(String userId, String content) async {
    final res = await _dio.post('/chat/$userId/messages', data: {'content': content, 'type': 'text'});
    return ChatMessage.fromJson(res.data['data'] as Map<String, dynamic>);
  }

  Future<void> markRead(String userId) async {
    await _dio.post('/chat/$userId/read');
  }
}

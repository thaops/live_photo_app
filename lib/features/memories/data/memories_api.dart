import 'package:dio/dio.dart';
import '../../../core/api/api_constants.dart';
import '../domain/memory_model.dart';

class MemoriesApi {
  const MemoriesApi(this._dio);
  final Dio _dio;

  Future<List<MemoryModel>> getMyMemories() async {
    final res = await _dio.get(ApiConstants.memoriesMy);
    return (res.data['data'] as List).map((e) => MemoryModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<Map<String, dynamic>> getMemoryDetail(String id) async {
    final res = await _dio.get('/memories/$id');
    return res.data['data'] as Map<String, dynamic>;
  }

  Future<MemoryModel> createMemory({required String title, required DateTime date, List<String>? memberUsernames}) async {
    final res = await _dio.post(ApiConstants.memories, data: {
      'title': title,
      'date': date.toIso8601String(),
      if (memberUsernames != null && memberUsernames.isNotEmpty) 'members': memberUsernames,
    });
    return MemoryModel.fromJson(res.data['data'] as Map<String, dynamic>);
  }

  Future<void> inviteMember(String memoryId, String username) async {
    await _dio.post('/memories/$memoryId/invite', data: {'username': username});
  }

  Future<void> leaveMemory(String memoryId) async {
    await _dio.delete('/memories/$memoryId/leave');
  }
}

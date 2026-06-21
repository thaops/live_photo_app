import 'package:dio/dio.dart';
import '../../../core/api/api_constants.dart';
import '../domain/feed_model.dart';

class FeedApi {
  const FeedApi(this._dio);
  final Dio _dio;

  Future<FeedResponse> getFeed({String? cursor, int limit = 10}) async {
    final res = await _dio.get(ApiConstants.feed, queryParameters: {
      'cursor': ?cursor,
      'limit': limit,
    });
    final data = res.data['data'] as Map<String, dynamic>;
    return FeedResponse(
      items: (data['items'] as List)
          .map((e) => LivingPhoto.fromJson(e as Map<String, dynamic>))
          .toList(),
      nextCursor: data['nextCursor'] as String?,
    );
  }

  Future<({bool liked, int likeCount})> toggleLike(String photoId) async {
    final res = await _dio.post('${ApiConstants.livingPhotos}/$photoId/like');
    final data = res.data['data'] as Map<String, dynamic>;
    return (liked: data['liked'] as bool, likeCount: data['likeCount'] as int);
  }

  Future<({List<CommentModel> items, String? nextCursor})> getComments(
    String photoId, {
    String? cursor,
    int limit = 20,
  }) async {
    final res = await _dio.get(
      '${ApiConstants.livingPhotos}/$photoId/comments',
      queryParameters: {
        'cursor': ?cursor,
        'limit': limit,
      },
    );
    final data = res.data['data'] as Map<String, dynamic>;
    return (
      items: (data['items'] as List)
          .map((e) => CommentModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      nextCursor: data['nextCursor'] as String?,
    );
  }

  Future<CommentModel> addComment(String photoId, String text) async {
    final res = await _dio.post(
      '${ApiConstants.livingPhotos}/$photoId/comments',
      data: {'text': text},
    );
    return CommentModel.fromJson(res.data['data'] as Map<String, dynamic>);
  }

  Future<void> deleteComment(String photoId, String commentId) async {
    await _dio.delete('${ApiConstants.livingPhotos}/$photoId/comments/$commentId');
  }
}

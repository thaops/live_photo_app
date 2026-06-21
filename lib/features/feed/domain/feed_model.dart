import '../../auth/domain/auth_model.dart';

UserModel _parseOwner(dynamic raw) {
  if (raw is Map<String, dynamic>) return UserModel.fromJson(raw);
  // raw is a String ID — populate didn't run
  final id = raw?.toString() ?? '';
  return UserModel(id: id, username: '', email: '', displayName: '');
}

class LivingPhoto {
  const LivingPhoto({
    required this.id,
    required this.owner,
    required this.frames,
    this.audioUrl,
    this.videoUrl,
    this.thumbnailUrl,
    this.caption,
    required this.durationMs,
    required this.createdAt,
    this.memoryId,
    this.likeCount = 0,
    this.isLikedByMe = false,
    this.commentCount = 0,
  });

  final String id;
  final UserModel owner;
  final List<String> frames;
  final String? audioUrl;
  final String? videoUrl;
  final String? thumbnailUrl;
  final String? caption;
  final int durationMs;
  final DateTime createdAt;
  final String? memoryId;
  final int likeCount;
  final bool isLikedByMe;
  final int commentCount;

  factory LivingPhoto.fromJson(Map<String, dynamic> json) => LivingPhoto(
        id: (json['_id'] ?? json['id'])?.toString() ?? '',
        owner: _parseOwner(json['ownerId'] ?? json['owner']),
        frames: List<String>.from(json['frames'] as List),
        audioUrl: json['audioUrl'] as String?,
        videoUrl: json['videoUrl'] as String?,
        thumbnailUrl: json['thumbnailUrl'] as String?,
        caption: json['caption'] as String?,
        durationMs: json['durationMs'] as int? ?? 3000,
        createdAt: DateTime.parse(json['createdAt'] as String),
        memoryId: json['memoryId'] as String?,
        likeCount: json['likeCount'] as int? ?? 0,
        isLikedByMe: json['isLikedByMe'] as bool? ?? false,
        commentCount: json['commentCount'] as int? ?? 0,
      );

  LivingPhoto copyWith({
    int? likeCount,
    bool? isLikedByMe,
    int? commentCount,
    String? videoUrl,
  }) =>
      LivingPhoto(
        id: id,
        owner: owner,
        frames: frames,
        audioUrl: audioUrl,
        videoUrl: videoUrl ?? this.videoUrl,
        thumbnailUrl: thumbnailUrl,
        caption: caption,
        durationMs: durationMs,
        createdAt: createdAt,
        memoryId: memoryId,
        likeCount: likeCount ?? this.likeCount,
        isLikedByMe: isLikedByMe ?? this.isLikedByMe,
        commentCount: commentCount ?? this.commentCount,
      );
}

class FeedResponse {
  const FeedResponse({required this.items, this.nextCursor});
  final List<LivingPhoto> items;
  final String? nextCursor;
}

class CommentModel {
  const CommentModel({
    required this.id,
    required this.author,
    required this.text,
    required this.createdAt,
  });

  final String id;
  final UserModel author;
  final String text;
  final DateTime createdAt;

  factory CommentModel.fromJson(Map<String, dynamic> json) => CommentModel(
        id: (json['_id'] ?? json['id'])?.toString() ?? '',
        author: UserModel.fromJson((json['authorId'] ?? json['author']) as Map<String, dynamic>),
        text: json['text'] as String,
        createdAt: DateTime.parse(json['createdAt'] as String),
      );
}

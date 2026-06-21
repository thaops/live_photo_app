import '../../auth/domain/auth_model.dart';
import '../../feed/domain/feed_model.dart';

class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.senderId,
    required this.receiverId,
    required this.content,
    required this.type,
    this.livingPhoto,
    required this.read,
    required this.createdAt,
  });

  final String id;
  final String senderId;
  final String receiverId;
  final String content;
  final String type;
  final LivingPhoto? livingPhoto;
  final bool read;
  final DateTime createdAt;

  factory ChatMessage.fromJson(Map<String, dynamic> json) => ChatMessage(
        id: (json['_id'] ?? json['id']) as String,
        senderId: json['senderId'] is Map
            ? (json['senderId'] as Map)['_id'] as String
            : json['senderId'] as String,
        receiverId: json['receiverId'] is Map
            ? (json['receiverId'] as Map)['_id'] as String
            : json['receiverId'] as String,
        content: json['content'] as String,
        type: json['type'] as String? ?? 'text',
        livingPhoto: json['livingPhotoId'] is Map
            ? LivingPhoto.fromJson(json['livingPhotoId'] as Map<String, dynamic>)
            : null,
        read: json['read'] as bool? ?? false,
        createdAt: DateTime.parse(json['createdAt'] as String),
      );
}

class Conversation {
  const Conversation({
    required this.user,
    required this.lastMessage,
    required this.unreadCount,
  });

  final UserModel user;
  final LastMessage lastMessage;
  final int unreadCount;

  factory Conversation.fromJson(Map<String, dynamic> json) => Conversation(
        user: UserModel.fromJson(json['user'] as Map<String, dynamic>),
        lastMessage: LastMessage.fromJson(json['lastMessage'] as Map<String, dynamic>),
        unreadCount: json['unreadCount'] as int? ?? 0,
      );
}

class LastMessage {
  const LastMessage({required this.content, required this.type, required this.createdAt, required this.senderId});
  final String content;
  final String type;
  final DateTime createdAt;
  final String senderId;

  factory LastMessage.fromJson(Map<String, dynamic> json) => LastMessage(
        content: json['content'] as String? ?? '',
        type: json['type'] as String? ?? 'text',
        createdAt: DateTime.parse(json['createdAt'] as String),
        senderId: json['senderId'] as String? ?? '',
      );
}

import '../../auth/domain/auth_model.dart';

class NotifModel {
  const NotifModel({
    required this.id,
    required this.type,
    required this.sender,
    required this.data,
    required this.read,
    required this.createdAt,
  });

  final String id;
  final String type;
  final UserModel? sender;
  final Map<String, dynamic> data;
  final bool read;
  final DateTime createdAt;

  factory NotifModel.fromJson(Map<String, dynamic> json) => NotifModel(
        id: json['_id'] as String,
        type: json['type'] as String,
        sender: json['sender'] != null ? UserModel.fromJson(json['sender'] as Map<String, dynamic>) : null,
        data: json['data'] as Map<String, dynamic>? ?? {},
        read: json['read'] as bool? ?? false,
        createdAt: DateTime.parse(json['createdAt'] as String),
      );
}

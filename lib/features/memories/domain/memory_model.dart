import '../../auth/domain/auth_model.dart';

class MemoryModel {
  const MemoryModel({
    required this.id,
    required this.title,
    required this.creatorId,
    required this.memberIds,
    this.members = const [],
    required this.date,
    required this.createdAt,
  });

  final String id;
  final String title;
  final String creatorId;
  final List<String> memberIds;
  final List<UserModel> members;
  final DateTime date;
  final DateTime createdAt;

  factory MemoryModel.fromJson(Map<String, dynamic> json) => MemoryModel(
        id: json['_id'] as String,
        title: json['title'] as String,
        creatorId: json['creatorId'] as String,
        memberIds: List<String>.from(json['memberIds'] as List),
        members: json['members'] != null
            ? (json['members'] as List).map((e) => UserModel.fromJson(e as Map<String, dynamic>)).toList()
            : [],
        date: DateTime.parse(json['date'] as String),
        createdAt: DateTime.parse(json['createdAt'] as String),
      );
}

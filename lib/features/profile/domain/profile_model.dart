class UserProfile {
  final String id;
  final String username;
  final String displayName;
  final String email;
  final String? avatarUrl;
  final String? bio;

  const UserProfile({
    required this.id,
    required this.username,
    required this.displayName,
    required this.email,
    this.avatarUrl,
    this.bio,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
        id: json['_id'] ?? json['id'] ?? '',
        username: json['username'] ?? '',
        displayName: json['displayName'] ?? '',
        email: json['email'] ?? '',
        avatarUrl: json['avatarUrl'],
        bio: json['bio'],
      );
}

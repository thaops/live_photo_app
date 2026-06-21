class UserModel {
  const UserModel({
    required this.id,
    required this.username,
    required this.email,
    required this.displayName,
    this.avatarUrl,
    this.bio,
  });

  final String id;
  final String username;
  final String email;
  final String displayName;
  final String? avatarUrl;
  final String? bio;

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
        id: (json['_id'] ?? json['id'])?.toString() ?? '',
        username: json['username'] as String? ?? '',
        email: json['email'] as String? ?? '',
        displayName: json['displayName'] as String? ?? json['username'] as String? ?? '',
        avatarUrl: json['avatarUrl'] as String?,
        bio: json['bio'] as String?,
      );

  Map<String, dynamic> toJson() => {
        '_id': id,
        'username': username,
        'email': email,
        'displayName': displayName,
        if (avatarUrl != null) 'avatarUrl': avatarUrl,
        if (bio != null) 'bio': bio,
      };

  UserModel copyWith({
    String? displayName,
    String? avatarUrl,
    String? bio,
  }) =>
      UserModel(
        id: id,
        username: username,
        email: email,
        displayName: displayName ?? this.displayName,
        avatarUrl: avatarUrl ?? this.avatarUrl,
        bio: bio ?? this.bio,
      );
}

class AuthState {
  const AuthState({this.user, this.token, this.loading = false, this.error});

  final UserModel? user;
  final String? token;
  final bool loading;
  final String? error;

  bool get isLoggedIn => token != null;

  AuthState copyWith({
    UserModel? user,
    String? token,
    bool? loading,
    String? error,
    bool clearError = false,
    bool clearToken = false,
  }) =>
      AuthState(
        user: user ?? this.user,
        token: clearToken ? null : (token ?? this.token),
        loading: loading ?? this.loading,
        error: clearError ? null : (error ?? this.error),
      );
}

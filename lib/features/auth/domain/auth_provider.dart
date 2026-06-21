import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../core/api/api_client.dart';
import '../../../core/push/push_service.dart';
import '../../../core/storage/secure_storage.dart';
import '../data/auth_api.dart';
import 'auth_model.dart';

part 'auth_provider.g.dart';

@riverpod
AuthApi authApi(Ref ref) => AuthApi(ref.watch(dioProvider));

@Riverpod(keepAlive: true)
class AuthNotifier extends _$AuthNotifier {
  @override
  AuthState build() {
    _init();
    return const AuthState();
  }

  Future<void> _init() async {
    final token = await ref.read(secureStorageProvider).getToken();
    if (token == null) return;
    state = state.copyWith(token: token, loading: true);
    try {
      final res = await ref.read(authApiProvider).getMe();
      final user = UserModel.fromJson(res['data'] as Map<String, dynamic>);
      state = state.copyWith(user: user, loading: false);
      PushService.setUser(user.id);
    } catch (_) {
      await ref.read(secureStorageProvider).deleteToken();
      state = const AuthState();
    }
  }

  Future<void> login(String email, String password) async {
    state = state.copyWith(loading: true, clearError: true);
    try {
      final res = await ref.read(authApiProvider).login(email: email, password: password);
      final data = res['data'] as Map<String, dynamic>;
      final token = data['token'] as String;
      await ref.read(secureStorageProvider).saveToken(token);
      // token saved — now fetch full user profile
      final meRes = await ref.read(authApiProvider).getMe();
      final user = UserModel.fromJson(meRes['data'] as Map<String, dynamic>);
      state = AuthState(token: token, user: user);
      PushService.setUser(user.id);
    } on Exception catch (e) {
      state = state.copyWith(loading: false, error: e.toString());
    }
  }

  Future<void> register(String username, String email, String password, String displayName) async {
    state = state.copyWith(loading: true, clearError: true);
    try {
      final res = await ref.read(authApiProvider).register(
            username: username,
            email: email,
            password: password,
            displayName: displayName,
          );
      final data = res['data'] as Map<String, dynamic>;
      final token = data['token'] as String;
      await ref.read(secureStorageProvider).saveToken(token);
      final meRes = await ref.read(authApiProvider).getMe();
      final user = UserModel.fromJson(meRes['data'] as Map<String, dynamic>);
      state = AuthState(token: token, user: user);
      PushService.setUser(user.id);
    } on Exception catch (e) {
      state = state.copyWith(loading: false, error: e.toString());
    }
  }

  Future<void> logout() async {
    await PushService.clearUser();
    await ref.read(secureStorageProvider).deleteToken();
    state = const AuthState();
  }

  void updateUser(UserModel user) {
    state = state.copyWith(user: user);
  }
}

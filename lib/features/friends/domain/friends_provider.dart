import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../core/api/api_client.dart';
import '../../auth/domain/auth_model.dart';
import '../data/friends_api.dart';

part 'friends_provider.g.dart';

@riverpod
FriendsApi friendsApi(Ref ref) => FriendsApi(ref.watch(dioProvider));

class FriendsState {
  const FriendsState({
    this.friends = const [],
    this.requests = const [],
    this.searchResults = const [],
    this.loading = false,
    this.error,
  });
  final List<Map<String, dynamic>> friends;
  final List<Map<String, dynamic>> requests;
  final List<UserModel> searchResults;
  final bool loading;
  final String? error;
}

@riverpod
class FriendsNotifier extends _$FriendsNotifier {
  @override
  FriendsState build() {
    Future.microtask(_load);
    return const FriendsState(loading: true);
  }

  Future<void> _load() async {
    try {
      final api = ref.read(friendsApiProvider);
      final friends = await api.getFriends();
      final requests = await api.getRequests();
      state = FriendsState(friends: friends, requests: requests);
    } on Exception catch (e) {
      state = FriendsState(error: e.toString());
    }
  }

  Future<void> search(String q) async {
    if (q.isEmpty) {
      state = FriendsState(friends: state.friends, requests: state.requests);
      return;
    }
    try {
      final raw = await ref.read(friendsApiProvider).searchUsers(q);
      final users = raw.map((e) => UserModel.fromJson(e)).toList();
      state = FriendsState(friends: state.friends, requests: state.requests, searchResults: users);
    } on Exception catch (e) {
      state = FriendsState(friends: state.friends, requests: state.requests, error: e.toString());
    }
  }

  Future<void> sendRequest(String username) async {
    await ref.read(friendsApiProvider).sendRequest(username);
  }

  Future<void> accept(String id) async {
    await ref.read(friendsApiProvider).acceptRequest(id);
    await _load();
  }

  Future<void> remove(String id) async {
    await ref.read(friendsApiProvider).removeFriend(id);
    await _load();
  }
}

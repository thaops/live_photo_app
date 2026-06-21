import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'session_provider.g.dart';

/// Tracks which photo IDs have auto-played in this session.
/// keepAlive = true so it survives widget rebuilds.
@Riverpod(keepAlive: true)
class SessionPlayed extends _$SessionPlayed {
  @override
  Set<String> build() => {};

  bool contains(String id) => state.contains(id);

  void markPlayed(String id) {
    if (!state.contains(id)) state = {...state, id};
  }
}

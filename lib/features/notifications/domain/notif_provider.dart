import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../core/api/api_client.dart';
import '../data/notif_api.dart';
import '../domain/notif_model.dart';

part 'notif_provider.g.dart';

@riverpod
NotifApi notifApi(Ref ref) => NotifApi(ref.watch(dioProvider));

@riverpod
Future<int> unreadCount(Ref ref) async {
  return ref.watch(notifApiProvider).getUnreadCount();
}

class NotifState {
  const NotifState({this.items = const [], this.loading = false, this.error});
  final List<NotifModel> items;
  final bool loading;
  final String? error;
}

@riverpod
class NotifNotifier extends _$NotifNotifier {
  @override
  NotifState build() {
    Future.microtask(_load);
    return const NotifState(loading: true);
  }

  Future<void> _load() async {
    state = const NotifState(loading: true);
    try {
      final items = await ref.read(notifApiProvider).getNotifications();
      state = NotifState(items: items);
    } on Exception catch (e) {
      state = NotifState(error: e.toString());
    }
  }

  Future<void> markAllRead() async {
    await ref.read(notifApiProvider).markAllRead();
    await _load();
    ref.invalidate(unreadCountProvider);
  }
}

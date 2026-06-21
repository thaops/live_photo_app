import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:socket_io_client/socket_io_client.dart' as io;
import '../../../core/api/api_client.dart';
import '../../../core/api/api_constants.dart';
import '../../../core/storage/secure_storage.dart';
import '../data/chat_api.dart';
import '../domain/chat_model.dart';

part 'chat_provider.g.dart';

@riverpod
ChatApi chatApi(Ref ref) => ChatApi(ref.watch(dioProvider));

// Conversations list
class ConversationsState {
  const ConversationsState({this.items = const [], this.loading = false, this.error});
  final List<Conversation> items;
  final bool loading;
  final String? error;
}

@riverpod
class ConversationsNotifier extends _$ConversationsNotifier {
  @override
  ConversationsState build() {
    Future.microtask(_load);
    return const ConversationsState(loading: true);
  }

  Future<void> _load() async {
    state = const ConversationsState(loading: true);
    try {
      final items = await ref.read(chatApiProvider).getConversations();
      state = ConversationsState(items: items);
    } on Exception catch (e) {
      state = ConversationsState(error: e.toString());
    }
  }

  void refresh() => _load();
}

// Single chat state
class ChatState {
  const ChatState({
    this.messages = const [],
    this.loading = false,
    this.loadingMore = false,
    this.nextCursor,
    this.error,
  });
  final List<ChatMessage> messages;
  final bool loading;
  final bool loadingMore;
  final String? nextCursor;
  final String? error;
}

@riverpod
class ChatNotifier extends _$ChatNotifier {
  @override
  ChatState build(String userId) {
    Future.microtask(() => _load(userId));
    return const ChatState(loading: true);
  }

  Future<void> _load(String userId) async {
    state = const ChatState(loading: true);
    try {
      final data = await ref.read(chatApiProvider).getMessages(userId);
      final items = (data['items'] as List)
          .map((e) => ChatMessage.fromJson(e as Map<String, dynamic>))
          .toList();
      state = ChatState(messages: items, nextCursor: data['nextCursor'] as String?);
    } on Exception catch (e) {
      state = ChatState(error: e.toString());
    }
  }

  void addMessage(ChatMessage msg) {
    state = ChatState(
      messages: [...state.messages, msg],
      nextCursor: state.nextCursor,
    );
  }
}

// Tổng số unread conversations (dùng cho badge bottom nav / topbar)
@riverpod
AsyncValue<int> unreadConversationsCount(Ref ref) {
  final state = ref.watch(conversationsNotifierProvider);
  if (state.loading) return const AsyncValue.loading();
  final total = state.items.fold(0, (sum, c) => sum + c.unreadCount);
  return AsyncValue.data(total);
}

// WebSocket chat socket
@Riverpod(keepAlive: true)
Future<io.Socket> chatSocket(Ref ref) async {
  final token = await ref.read(secureStorageProvider).getToken();
  final socket = io.io(
    '${ApiConstants.wsUrl}/chat',
    io.OptionBuilder()
        .setTransports(['websocket'])
        .setAuth({'token': token})
        .disableAutoConnect()
        .build(),
  );
  socket.connect();
  ref.onDispose(socket.dispose);
  return socket;
}

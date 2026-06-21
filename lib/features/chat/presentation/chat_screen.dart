import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:socket_io_client/socket_io_client.dart' as io;
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/avatar_widget.dart';
import '../../../shared/widgets/error_view.dart';
import '../../auth/domain/auth_model.dart';
import '../../auth/domain/auth_provider.dart';
import '../domain/chat_model.dart';
import '../domain/chat_provider.dart';
import 'widgets/message_bubble.dart';
import 'widgets/chat_input_bar.dart';

class ChatScreen extends ConsumerStatefulWidget {
  const ChatScreen({super.key, required this.otherUser});
  final UserModel otherUser;

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final _scrollCtrl = ScrollController();
  bool _isTyping = false;
  io.Socket? _socket;

  @override
  void initState() {
    super.initState();
    _initSocket();
  }

  Future<void> _initSocket() async {
    final socket = await ref.read(chatSocketProvider.future);
    _socket = socket;

    socket.on('chat:message', (data) {
      final msg = ChatMessage.fromJson(data as Map<String, dynamic>);
      if (msg.senderId == widget.otherUser.id || msg.receiverId == widget.otherUser.id) {
        ref.read(chatNotifierProvider(widget.otherUser.id).notifier).addMessage(msg);
        _scrollToBottom();
      }
    });

    socket.on('chat:typing', (data) {
      final senderId = (data as Map)['senderId'] as String?;
      if (senderId == widget.otherUser.id) {
        if (mounted) setState(() => _isTyping = (data['typing'] as bool?) ?? false);
      }
    });

    // Mark read
    await ref.read(chatApiProvider).markRead(widget.otherUser.id);
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _sendMessage(String content) {
    if (content.trim().isEmpty) return;
    _socket?.emit('chat:send', {
      'receiverId': widget.otherUser.id,
      'content': content.trim(),
      'type': 'text',
    });
  }

  void _onTyping(bool typing) {
    _socket?.emit('chat:typing', {'receiverId': widget.otherUser.id, 'typing': typing});
  }

  @override
  void dispose() {
    _scrollCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final chatState = ref.watch(chatNotifierProvider(widget.otherUser.id));
    final myId = ref.watch(authNotifierProvider).user?.id ?? '';

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Row(
          children: [
            AvatarWidget(
              url: widget.otherUser.avatarUrl,
              displayName: widget.otherUser.displayName,
              radius: 18,
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.otherUser.displayName,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
                if (_isTyping)
                  const Text('đang nhập...', style: TextStyle(fontSize: 12, color: AppColors.secondary)),
              ],
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: chatState.loading
                ? const Center(child: CircularProgressIndicator())
                : chatState.error != null
                    ? ErrorView(
                        message: chatState.error!,
                        onRetry: () => ref.invalidate(chatNotifierProvider(widget.otherUser.id)),
                      )
                    : _MessageList(
                        messages: chatState.messages,
                        myId: myId,
                        scrollController: _scrollCtrl,
                      ),
          ),
          ChatInputBar(
            onSend: _sendMessage,
            onTypingChanged: _onTyping,
          ),
        ],
      ),
    );
  }
}

class _MessageList extends StatelessWidget {
  const _MessageList({required this.messages, required this.myId, required this.scrollController});
  final List<ChatMessage> messages;
  final String myId;
  final ScrollController scrollController;

  @override
  Widget build(BuildContext context) {
    if (messages.isEmpty) {
      return const Center(
        child: Text('Hãy gửi tin nhắn đầu tiên!', style: TextStyle(color: AppColors.onSurfaceMuted)),
      );
    }

    return ListView.builder(
      controller: scrollController,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      itemCount: messages.length,
      itemBuilder: (_, i) {
        final msg = messages[i];
        final isMe = msg.senderId == myId;

        // Date separator
        final showDate = i == 0 ||
            !_isSameDay(messages[i - 1].createdAt, msg.createdAt);

        return Column(
          children: [
            if (showDate) _DateSeparator(date: msg.createdAt),
            MessageBubble(message: msg, isMe: isMe),
          ],
        );
      },
    );
  }

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}

class _DateSeparator extends StatelessWidget {
  const _DateSeparator({required this.date});
  final DateTime date;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          decoration: BoxDecoration(
            color: AppColors.chipBg,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            DateFormat('EEEE, dd MMMM', 'vi').format(date),
            style: const TextStyle(fontSize: 12, color: AppColors.secondary, fontWeight: FontWeight.w500),
          ),
        ),
      ),
    );
  }
}

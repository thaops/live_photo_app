import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/avatar_widget.dart';
import '../../../shared/widgets/error_view.dart';
import '../domain/chat_provider.dart';

class ConversationsScreen extends ConsumerWidget {
  const ConversationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(conversationsNotifierProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Tin nhắn')),
      body: state.loading
          ? const Center(child: CircularProgressIndicator())
          : state.error != null
              ? ErrorView(message: state.error!, onRetry: () => ref.read(conversationsNotifierProvider.notifier).refresh())
              : state.items.isEmpty
                  ? const Center(child: Text('Chưa có tin nhắn nào', style: TextStyle(color: AppColors.onSurfaceMuted)))
                  : ListView.separated(
                      itemCount: state.items.length,
                      separatorBuilder: (_, _) => const Divider(height: 1, indent: 76),
                      itemBuilder: (_, i) {
                        final conv = state.items[i];
                        final timeStr = DateFormat('HH:mm').format(conv.lastMessage.createdAt.toLocal());
                        return ListTile(
                          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
                          leading: AvatarWidget(
                            url: conv.user.avatarUrl,
                            displayName: conv.user.displayName,
                            radius: 24,
                          ),
                          title: Text(
                            conv.user.displayName,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          subtitle: Text(
                            conv.lastMessage.type == 'living_photo'
                                ? '📸 Đã chia sẻ một khoảnh khắc'
                                : conv.lastMessage.content,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: conv.unreadCount > 0
                                  ? AppColors.onSurface
                                  : AppColors.onSurfaceMuted,
                              fontWeight: conv.unreadCount > 0
                                  ? FontWeight.w500
                                  : FontWeight.w400,
                            ),
                          ),
                          trailing: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(timeStr, style: const TextStyle(fontSize: 12, color: AppColors.onSurfaceMuted)),
                              if (conv.unreadCount > 0) ...[
                                const SizedBox(height: 4),
                                Container(
                                  width: 20,
                                  height: 20,
                                  decoration: const BoxDecoration(
                                    color: AppColors.primary,
                                    shape: BoxShape.circle,
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    '${conv.unreadCount}',
                                    style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700),
                                  ),
                                ),
                              ],
                            ],
                          ),
                          onTap: () => context.push('/chat/${conv.user.id}', extra: conv.user),
                        );
                      },
                    ),
    );
  }
}

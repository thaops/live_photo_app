import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/avatar_widget.dart';
import '../../../shared/widgets/error_view.dart';
import '../domain/notif_model.dart';
import '../domain/notif_provider.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(notifNotifierProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Thông báo'),
        actions: [
          TextButton(
            onPressed: () => ref.read(notifNotifierProvider.notifier).markAllRead(),
            child: const Text('Đọc tất cả'),
          ),
        ],
      ),
      body: state.loading
          ? const Center(child: CircularProgressIndicator())
          : state.error != null
              ? ErrorView(
                  message: state.error!,
                  onRetry: () => ref.invalidate(notifNotifierProvider),
                )
              : state.items.isEmpty
                  ? const Center(child: Text('Không có thông báo', style: TextStyle(color: AppColors.onSurfaceMuted)))
                  : ListView.separated(
                      itemCount: state.items.length,
                      separatorBuilder: (_, _) => const Divider(height: 1),
                      itemBuilder: (_, i) => _NotifTile(notif: state.items[i]),
                    ),
    );
  }
}

class _NotifTile extends StatelessWidget {
  const _NotifTile({required this.notif});
  final NotifModel notif;

  String get _text => switch (notif.type) {
        'friend_request' => '${notif.sender?.displayName ?? '?'} đã gửi lời mời kết bạn',
        'memory_invite' => '${notif.sender?.displayName ?? '?'} đã mời bạn vào memory',
        'new_post' => '${notif.sender?.displayName ?? '?'} đã đăng ảnh mới',
        _ => notif.type,
      };

  IconData get _icon => switch (notif.type) {
        'friend_request' => Icons.person_add_rounded,
        'memory_invite' => Icons.collections_bookmark_rounded,
        'new_post' => Icons.photo_rounded,
        _ => Icons.notifications_rounded,
      };

  @override
  Widget build(BuildContext context) {
    final timeStr = DateFormat('dd/MM HH:mm').format(notif.createdAt.toLocal());
    return ListTile(
      tileColor: notif.read ? null : AppColors.primary.withValues(alpha: 0.04),
      leading: notif.sender != null
          ? AvatarWidget(url: notif.sender!.avatarUrl, displayName: notif.sender!.displayName)
          : CircleAvatar(backgroundColor: AppColors.secondary, child: Icon(_icon, color: Colors.white, size: 18)),
      title: Text(_text, style: const TextStyle(fontSize: 14)),
      subtitle: Text(timeStr, style: const TextStyle(fontSize: 12, color: AppColors.onSurfaceMuted)),
      trailing: notif.read ? null : Container(width: 8, height: 8, decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle)),
    );
  }
}

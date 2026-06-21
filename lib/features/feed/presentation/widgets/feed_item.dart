import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/avatar_widget.dart';
import '../../../../shared/widgets/living_frame_player.dart';
import '../../../auth/domain/auth_model.dart';
import '../../../auth/domain/auth_provider.dart';
import '../../../chat/domain/chat_provider.dart';
import '../../../friends/domain/friends_provider.dart';
import '../../domain/feed_model.dart';
import '../../domain/feed_provider.dart';

/// Dark story-style feed post (Locket / BeReal layout).
/// One post per vertical PageView page.
class FeedItem extends ConsumerWidget {
  const FeedItem({super.key, required this.photo, this.isActive = false});
  final LivingPhoto photo;

  /// True when this post is the currently visible page in the vertical PageView.
  /// Drives replay-on-activation of the [LivingFramePlayer].
  final bool isActive;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ColoredBox(
      color: AppColors.darkBg,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Leave room for the persistent FeedTopBar overlaid on top.
            const SizedBox(height: 64),
            const Spacer(),
            _StoryMedia(photo: photo, isActive: isActive),
            _StoryCaption(photo: photo),
            const SizedBox(height: 12),
            _StoryOwner(photo: photo),
            const Spacer(),
            _StoryReplyBar(photo: photo),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}

// ── Media: large square 1:1 living frame (Locket-style) ──────────────────────

class _StoryMedia extends StatelessWidget {
  const _StoryMedia({required this.photo, required this.isActive});
  final LivingPhoto photo;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: LivingFramePlayer(
          photoId: photo.id,
          frames: photo.frames,
          durationMs: photo.durationMs,
          audioUrl: photo.audioUrl,
          videoUrl: photo.videoUrl,
          thumbnailUrl: photo.thumbnailUrl,
          isActive: isActive,
          replayOnReactivate: true,
          aspectRatio: 1,
          sizeFactor: 1.0,
        ),
      ),
    );
  }
}

// ── Caption (only when present) ──────────────────────────────────────────────

class _StoryCaption extends StatelessWidget {
  const _StoryCaption({required this.photo});
  final LivingPhoto photo;

  @override
  Widget build(BuildContext context) {
    final caption = photo.caption;
    if (caption == null || caption.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 14, 24, 0),
      child: Text(
        caption,
        textAlign: TextAlign.center,
        style: AppTextStyles.bodyLg.copyWith(
          color: AppColors.onDark,
          shadows: const [
            Shadow(color: AppColors.overlayScrim, blurRadius: 4),
          ],
        ),
      ),
    );
  }
}

// ── Owner row: avatar · name · time ──────────────────────────────────────────

class _StoryOwner extends ConsumerWidget {
  const _StoryOwner({required this.photo});
  final LivingPhoto photo;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final timeStr =
        DateFormat('dd MMM, HH:mm', 'vi').format(photo.createdAt.toLocal());
    final currentUserId = ref.watch(authNotifierProvider).user?.id;
    final isCurrentUser = currentUserId == photo.owner.id;

    void navigateToProfile() {
      if (!isCurrentUser) context.push('/users/${photo.owner.username}');
    }

    return GestureDetector(
      onTap: navigateToProfile,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AvatarWidget(
            url: photo.owner.avatarUrl,
            displayName: photo.owner.displayName,
            radius: 16,
          ),
          const SizedBox(width: 6),
          Text(
            photo.owner.displayName,
            style: AppTextStyles.labelMd.copyWith(
              color: AppColors.onDark,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            timeStr,
            style:
                AppTextStyles.caption.copyWith(color: AppColors.onDarkMuted),
          ),
        ],
      ),
    );
  }
}

// ── Reply bar: pill input → sends a DM to the post owner ─────────────────────

class _StoryReplyBar extends ConsumerStatefulWidget {
  const _StoryReplyBar({required this.photo});
  final LivingPhoto photo;

  @override
  ConsumerState<_StoryReplyBar> createState() => _StoryReplyBarState();
}

class _StoryReplyBarState extends ConsumerState<_StoryReplyBar> {
  final _ctrl = TextEditingController();
  bool _sending = false;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _send(String text) async {
    final content = text.trim();
    if (content.isEmpty || _sending) return;
    final ownerId = widget.photo.owner.id;
    final currentUserId = ref.read(authNotifierProvider).user?.id;
    if (ownerId.isEmpty || ownerId == currentUserId) return;

    setState(() => _sending = true);
    try {
      await ref.read(chatApiProvider).sendMessage(ownerId, content);
      if (!mounted) return;
      _ctrl.clear();
      FocusScope.of(context).unfocus();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Đã gửi tin nhắn')),
      );
    } on Exception {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gửi tin nhắn thất bại')),
      );
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        height: 44,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: AppColors.darkSurfaceHi,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppColors.glassBorder),
        ),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _ctrl,
                enabled: !_sending,
                textInputAction: TextInputAction.send,
                onSubmitted: _send,
                style: AppTextStyles.bodyLg
                    .copyWith(color: AppColors.onDark, fontSize: 15),
                decoration: InputDecoration(
                  isDense: true,
                  border: InputBorder.none,
                  hintText: 'Send message...',
                  hintStyle: AppTextStyles.bodyLg.copyWith(
                    color: AppColors.onDarkMuted,
                    fontSize: 15,
                  ),
                ),
              ),
            ),
            _EmojiTap(emoji: '🔥', onTap: () => _send('🔥')),
            _EmojiTap(emoji: '💖', onTap: () => _send('💖')),
            _EmojiTap(emoji: '😊', onTap: () => _send('😊')),
          ],
        ),
      ),
    );
  }
}

class _EmojiTap extends StatelessWidget {
  const _EmojiTap({required this.emoji, required this.onTap});
  final String emoji;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 5),
        child: Text(emoji, style: const TextStyle(fontSize: 20)),
      ),
    );
  }
}

// ── Persistent top bar: avatar · audience pill · bell ────────────────────────
// Rendered once over the whole feed PageView (camera + posts) so it never
// rebuilds/flickers per page.

class FeedTopBar extends ConsumerWidget {
  const FeedTopBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(authNotifierProvider.select((s) => s.user));
    final selectedFriend = ref.watch(selectedFriendFilterProvider);
    final friends = _friendUsers(ref.watch(friendsNotifierProvider).friends);

    final audienceLabel = selectedFriend == null
        ? 'Everyone'
        : friends
                .firstWhere(
                  (u) => u.id == selectedFriend,
                  orElse: () => const UserModel(
                    id: '',
                    username: '',
                    email: '',
                    displayName: 'Everyone',
                  ),
                )
                .displayName;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.darkSurface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.glassBorder),
        ),
        child: Row(
          children: [
            AvatarWidget(
              url: me?.avatarUrl,
              displayName: me?.displayName ?? '',
              radius: 20,
            ),
            Expanded(
              child: Center(
                child: GestureDetector(
                  onTap: () => _showAudienceSheet(context, ref, friends),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 7),
                    decoration: BoxDecoration(
                      color: AppColors.darkSurfaceHi,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: Text(
                            audienceLabel,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.labelMd
                                .copyWith(color: AppColors.onDark),
                          ),
                        ),
                        const SizedBox(width: 2),
                        const Icon(Icons.keyboard_arrow_down,
                            size: 18, color: AppColors.onDark),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            GestureDetector(
              onTap: () => context.push('/notifications'),
              child: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppColors.darkSurface,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.glassBorder),
                ),
                child: const Icon(Icons.notifications_outlined,
                    size: 18, color: AppColors.onDark),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Friend list arrives as raw membership maps; each holds the friend user
  // under `receiver` or `requester` (same shape as friends_screen).
  static List<UserModel> _friendUsers(List<Map<String, dynamic>> raw) {
    final users = <UserModel>[];
    for (final f in raw) {
      final node = (f['receiver'] ?? f['requester']) as Map<String, dynamic>?;
      if (node != null) users.add(UserModel.fromJson(node));
    }
    return users;
  }

  // Client-side audience filter — sets selectedFriendFilterProvider only.
  void _showAudienceSheet(
    BuildContext context,
    WidgetRef ref,
    List<UserModel> friends,
  ) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.darkSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(Icons.public, color: AppColors.onDark),
              title: Text('Everyone',
                  style:
                      AppTextStyles.bodyLg.copyWith(color: AppColors.onDark)),
              onTap: () {
                ref.read(selectedFriendFilterProvider.notifier).select(null);
                Navigator.pop(context);
              },
            ),
            if (friends.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 20),
                child: Text('Chưa có bạn bè',
                    style: AppTextStyles.bodyLg
                        .copyWith(color: AppColors.onDarkMuted)),
              )
            else
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: friends.length,
                  itemBuilder: (_, i) {
                    final u = friends[i];
                    return ListTile(
                      leading: AvatarWidget(
                        url: u.avatarUrl,
                        displayName: u.displayName,
                        radius: 18,
                      ),
                      title: Text(u.displayName,
                          style: AppTextStyles.bodyLg
                              .copyWith(color: AppColors.onDark)),
                      onTap: () {
                        ref
                            .read(selectedFriendFilterProvider.notifier)
                            .select(u.id);
                        Navigator.pop(context);
                      },
                    );
                  },
                ),
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:video_thumbnail/video_thumbnail.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/avatar_widget.dart';
import '../../auth/domain/auth_provider.dart';
import '../../capture/domain/capture_provider.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  Future<void> _testUpload(BuildContext context, WidgetRef ref) async {
    final xFile = await ImagePicker().pickVideo(source: ImageSource.gallery);
    if (xFile == null) return;

    ref.read(captureNotifierProvider.notifier).reset();
    final videoFile = File(xFile.path);

    // Extract thumbnail frame làm cover
    final tmpDir = await getTemporaryDirectory();
    final thumbPath = await VideoThumbnail.thumbnailFile(
      video: xFile.path,
      thumbnailPath: tmpDir.path,
      imageFormat: ImageFormat.JPEG,
      quality: 85,
    );
    if (thumbPath == null) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Không lấy được thumbnail')),
        );
      }
      return;
    }
    final coverFile = File(thumbPath);
    ref.read(captureNotifierProvider.notifier).setVideoClip(videoFile, coverFile);

    // ignore: avoid_print
    print('[TestUpload] picked video: ${xFile.path}, calling upload()');
    await ref.read(captureNotifierProvider.notifier).upload();

    final state = ref.read(captureNotifierProvider);
    // ignore: avoid_print
    print('[TestUpload] done — phase: ${state.phase}, error: ${state.error}');

    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(state.error != null
          ? 'LỖI: ${state.error}'
          : state.success
              ? 'Upload thành công!'
              : 'phase: ${state.phase}'),
      duration: const Duration(seconds: 6),
    ));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authNotifierProvider).user;
    final capture = ref.watch(captureNotifierProvider);
    if (user == null) return const SizedBox();

    return Scaffold(
      appBar: AppBar(
        title: Text(user.username),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_rounded),
            onPressed: () => ref.read(authNotifierProvider.notifier).logout(),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            AvatarWidget(url: user.avatarUrl, displayName: user.displayName, radius: 44),
            const SizedBox(height: 12),
            Text(user.displayName, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
            const SizedBox(height: 4),
            Text('@${user.username}', style: const TextStyle(color: AppColors.onSurfaceMuted)),
            if (user.bio != null && user.bio!.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(user.bio!, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.onSurfaceMuted)),
            ],
            const SizedBox(height: 20),

            // ── TEST UPLOAD ──
            FilledButton.icon(
              onPressed: capture.loading
                  ? null
                  : () => _testUpload(context, ref),
              icon: capture.loading
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white),
                    )
                  : const Icon(Icons.upload_rounded),
              label: Text(capture.loading
                  ? 'Đang upload ${capture.uploadedCount}/${capture.totalCount}...'
                  : 'TEST UPLOAD VIDEO'),
              style: FilledButton.styleFrom(
                  backgroundColor: Colors.deepOrange,
                  minimumSize: const Size(double.infinity, 48)),
            ),
            if (capture.error != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(capture.error!,
                    style: const TextStyle(color: Colors.red, fontSize: 12)),
              ),
            const SizedBox(height: 12),
            // ── END TEST ──

            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => context.push('/profile/edit'),
                    icon: const Icon(Icons.edit_outlined, size: 16),
                    label: const Text('Chỉnh sửa'),
                    style: OutlinedButton.styleFrom(foregroundColor: AppColors.primary, side: const BorderSide(color: AppColors.primary)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => context.push('/friends'),
                    icon: const Icon(Icons.people_outline_rounded, size: 16),
                    label: const Text('Bạn bè'),
                    style: OutlinedButton.styleFrom(foregroundColor: AppColors.secondary, side: const BorderSide(color: AppColors.secondary)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => context.push('/memories'),
                    icon: const Icon(Icons.collections_bookmark_outlined, size: 16),
                    label: const Text('Memories'),
                    style: OutlinedButton.styleFrom(foregroundColor: AppColors.secondary, side: const BorderSide(color: AppColors.secondary)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

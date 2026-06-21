import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/primary_button.dart';
import '../domain/capture_provider.dart';
import 'video_edit_screen.dart';
import '../domain/video_processor.dart';
import 'widgets/caption_field.dart';
import 'widgets/frame_strip_preview.dart';

class CaptureScreen extends ConsumerWidget {
  const CaptureScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(captureNotifierProvider);

    ref.listen(captureNotifierProvider, (_, next) {
      if (next.success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Đã đăng thành công!')),
        );
        ref.read(captureNotifierProvider.notifier).reset();
      }
      if (next.error != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next.error!),
            backgroundColor: AppColors.error,
          ),
        );
      }
    });

    return Scaffold(
      appBar: AppBar(title: const Text('Ghi lại')),
      body: Column(
        children: [
          if (state.loading) _UploadProgressBar(state: state),
          Expanded(
            child: state.frames.isEmpty
                ? _EmptyCapture(
                    onPickPhotos: () => _pickFrames(context, ref),
                    onPickVideo: () => _pickVideo(context, ref),
                  )
                : SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        if (state.videoClip != null)
                          _VideoModeChip(onClear: () {
                            ref
                                .read(captureNotifierProvider.notifier)
                                .reset();
                          }),
                        FrameStripPreview(
                          frames: state.frames.map((f) => f.path).toList(),
                          onAddMore: state.videoClip != null
                              ? null
                              : () => _pickFrames(context, ref),
                        ),
                        const SizedBox(height: 20),
                        CaptionField(
                          value: state.caption,
                          onChanged:
                              ref.read(captureNotifierProvider.notifier).setCaption,
                        ),
                        const SizedBox(height: 32),
                        PrimaryButton(
                          label: state.phase == CapturePhase.creating
                              ? 'Đang lưu...'
                              : 'Đăng',
                          onPressed: state.loading
                              ? null
                              : () => ref
                                  .read(captureNotifierProvider.notifier)
                                  .upload(),
                          loading: state.loading,
                        ),
                      ],
                    ),
                  ),
          ),
        ],
      ),
      floatingActionButton: state.frames.isEmpty || state.videoClip != null
          ? null
          : FloatingActionButton(
              onPressed: state.loading ? null : () => _pickFrames(context, ref),
              backgroundColor: AppColors.primary,
              child: const Icon(
                Icons.add_photo_alternate_outlined,
                color: Colors.white,
              ),
            ),
    );
  }

  Future<void> _pickFrames(BuildContext context, WidgetRef ref) async {
    final picker = ImagePicker();
    final files = await picker.pickMultiImage(limit: 60);
    for (final f in files) {
      ref.read(captureNotifierProvider.notifier).addFrame(File(f.path));
    }
  }

  Future<void> _pickVideo(BuildContext context, WidgetRef ref) async {
    final picked = await ImagePicker().pickVideo(source: ImageSource.gallery);
    if (picked == null) return;

    if (!context.mounted) return;
    final startMs = await Navigator.push<int>(
      context,
      MaterialPageRoute(
        builder: (_) => VideoEditScreen(video: File(picked.path)),
      ),
    );
    if (startMs == null) return;

    final result = await VideoProcessor.process(File(picked.path), startMs);
    ref
        .read(captureNotifierProvider.notifier)
        .setVideoClip(result.clip, result.cover);
  }
}

class _VideoModeChip extends StatelessWidget {
  const _VideoModeChip({required this.onClear});
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Chip(
            avatar: const Icon(Icons.videocam, size: 16, color: AppColors.primary),
            label: const Text(
              'Video 2.4s',
              style: TextStyle(fontSize: 12, color: AppColors.primary),
            ),
            backgroundColor: AppColors.primary.withValues(alpha: 0.08),
            side: const BorderSide(color: AppColors.primary, width: 0.5),
            padding: const EdgeInsets.symmetric(horizontal: 4),
            deleteIcon: const Icon(Icons.close, size: 14, color: AppColors.primary),
            onDeleted: onClear,
          ),
        ],
      ),
    );
  }
}

class _UploadProgressBar extends StatelessWidget {
  const _UploadProgressBar({required this.state});
  final CaptureState state;

  @override
  Widget build(BuildContext context) {
    final isUploading = state.phase == CapturePhase.uploading;
    final progress = state.totalCount > 0
        ? state.uploadedCount / state.totalCount
        : null;
    final label = isUploading
        ? 'Đang tải lên ${state.uploadedCount}/${state.totalCount}...'
        : 'Đang lưu...';

    return Container(
      color: AppColors.primary.withValues(alpha: 0.06),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: const TextStyle(fontSize: 13, color: AppColors.primary)),
          const SizedBox(height: 6),
          LinearProgressIndicator(
            value: progress,
            backgroundColor: AppColors.primary.withValues(alpha: 0.15),
            valueColor: const AlwaysStoppedAnimation(AppColors.primary),
            minHeight: 4,
            borderRadius: BorderRadius.circular(2),
          ),
        ],
      ),
    );
  }
}

class _EmptyCapture extends StatelessWidget {
  const _EmptyCapture({
    required this.onPickPhotos,
    required this.onPickVideo,
  });
  final VoidCallback onPickPhotos;
  final VoidCallback onPickVideo;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.add_photo_alternate_outlined,
            size: 80,
            color: AppColors.secondary,
          ),
          const SizedBox(height: 16),
          const Text(
            'Chọn ảnh để tạo Living Photo',
            style: TextStyle(color: AppColors.onSurfaceMuted),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: onPickPhotos,
            icon: const Icon(Icons.photo_library_outlined),
            label: const Text('Chọn ảnh'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: onPickVideo,
            icon: const Icon(Icons.videocam_outlined),
            label: const Text('Chọn video'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primary,
              side: const BorderSide(color: AppColors.primary),
            ),
          ),
        ],
      ),
    );
  }
}

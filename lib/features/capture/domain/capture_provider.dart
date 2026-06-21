import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../core/api/api_client.dart';
import '../data/capture_api.dart';

part 'capture_provider.g.dart';

@riverpod
CaptureApi captureApi(Ref ref) => CaptureApi(ref.watch(dioProvider));

enum CapturePhase { idle, picking, uploading, creating, done }

class CaptureState {
  const CaptureState({
    this.frames = const [],
    this.audioFile,
    this.videoClip,
    this.videoCover,
    this.caption = '',
    this.phase = CapturePhase.idle,
    this.uploadedCount = 0,
    this.totalCount = 0,
    this.error,
  });

  final List<File> frames;
  final File? audioFile;

  /// File video đã trim (2.4s).
  final File? videoClip;

  /// Frame cover image trích từ video.
  final File? videoCover;

  final String caption;
  final CapturePhase phase;
  final int uploadedCount;
  final int totalCount;
  final String? error;

  bool get loading =>
      phase == CapturePhase.uploading || phase == CapturePhase.creating;

  bool get success => phase == CapturePhase.done;

  CaptureState copyWith({
    List<File>? frames,
    File? audioFile,
    File? videoClip,
    File? videoCover,
    bool clearVideoClip = false,
    String? caption,
    CapturePhase? phase,
    int? uploadedCount,
    int? totalCount,
    String? error,
    bool clearError = false,
  }) =>
      CaptureState(
        frames: frames ?? this.frames,
        audioFile: audioFile ?? this.audioFile,
        videoClip: clearVideoClip ? null : (videoClip ?? this.videoClip),
        videoCover: clearVideoClip ? null : (videoCover ?? this.videoCover),
        caption: caption ?? this.caption,
        phase: phase ?? this.phase,
        uploadedCount: uploadedCount ?? this.uploadedCount,
        totalCount: totalCount ?? this.totalCount,
        error: clearError ? null : (error ?? this.error),
      );
}

@Riverpod(keepAlive: true)
class CaptureNotifier extends _$CaptureNotifier {
  @override
  CaptureState build() => const CaptureState();

  void addFrame(File frame) {
    state = state.copyWith(frames: [...state.frames, frame]);
  }

  void removeFrame(int index) {
    final updated = List<File>.from(state.frames)..removeAt(index);
    state = state.copyWith(frames: updated);
  }

  void setAudio(File audio) {
    state = state.copyWith(audioFile: audio);
  }

  void setCaption(String caption) {
    state = state.copyWith(caption: caption);
  }

  void setVideoClip(File clip, File cover) {
    state = state.copyWith(videoClip: clip, videoCover: cover, frames: [cover]);
  }

  void reset() {
    state = const CaptureState();
  }

  Future<void> upload({String? memoryId}) async {
    if (state.frames.isEmpty) {
      state = state.copyWith(error: 'Chưa có nội dung để đăng');
      return;
    }

    final hasAudio = state.audioFile != null;
    final hasVideo = state.videoClip != null;

    // Video mode: 1 asset (video clip) + optional audio
    // Photo mode: N frames + optional audio
    final total = hasVideo
        ? 1 + (hasAudio ? 1 : 0)
        : state.frames.length + (hasAudio ? 1 : 0);

    state = state.copyWith(
      phase: CapturePhase.uploading,
      uploadedCount: 0,
      totalCount: total,
      clearError: true,
    );

    try {
      final api = ref.read(captureApiProvider);

      final intent = await api.getUploadIntent(
        frameCount: hasVideo ? 0 : state.frames.length,
        hasAudio: hasAudio,
        hasVideo: hasVideo,
      );

      String? videoUrl;
      String thumbnailUrl;
      final frameUrls = <String>[];

      if (hasVideo) {
        // Upload video clip
        final vu = intent['videoUploadUrl'] as Map<String, dynamic>;
        videoUrl = await api.uploadToCloudinary(
          uploadUrl: vu['url'] as String,
          signature: vu['signature'] as String,
          apiKey: vu['apiKey'] as String,
          timestamp: vu['timestamp'] as int,
          publicId: vu['publicId'] as String,
          folder: vu['folder'] as String? ?? 'videos',
          resourceType: 'video',
          file: state.videoClip!,
        );
        state = state.copyWith(uploadedCount: 1);

        // Upload cover as thumbnail — dùng coverUploadUrl riêng (resource_type: image)
        // Nếu server không trả coverUploadUrl thì fallback lấy từ uploadUrls[0]
        final coverIntent = intent['coverUploadUrl'] as Map<String, dynamic>?
            ?? (intent['uploadUrls'] as List?)?.firstOrNull as Map<String, dynamic>?;
        if (coverIntent == null) {
          throw Exception('Missing coverUploadUrl in upload intent');
        }
        final coverUrl = await api.uploadToCloudinary(
          uploadUrl: coverIntent['url'] as String,
          signature: coverIntent['signature'] as String,
          apiKey: coverIntent['apiKey'] as String,
          timestamp: coverIntent['timestamp'] as int,
          publicId: coverIntent['publicId'] as String,
          folder: coverIntent['folder'] as String? ?? 'frames',
          resourceType: 'image',
          file: state.videoCover!,
        );
        thumbnailUrl = coverUrl;
      } else {
        // Upload frames
        final uploadUrls =
            List<Map<String, dynamic>>.from(intent['uploadUrls'] as List);

        for (var i = 0; i < state.frames.length; i++) {
          final urlData = uploadUrls[i];
          final url = await api.uploadToCloudinary(
            uploadUrl: urlData['url'] as String,
            signature: urlData['signature'] as String,
            apiKey: urlData['apiKey'] as String,
            timestamp: urlData['timestamp'] as int,
            publicId: urlData['publicId'] as String,
            folder: urlData['folder'] as String? ?? 'frames',
            resourceType: urlData['resourceType'] as String? ?? 'image',
            file: state.frames[i],
          );
          frameUrls.add(url);
          state = state.copyWith(uploadedCount: i + 1);
        }
        if (frameUrls.isEmpty) {
          throw Exception('All frame uploads failed — no URLs collected');
        }
        thumbnailUrl = frameUrls.first;
      }

      String? audioUrl;
      if (hasAudio && intent['audioUploadUrl'] != null) {
        final au = intent['audioUploadUrl'] as Map<String, dynamic>;
        audioUrl = await api.uploadToCloudinary(
          uploadUrl: au['url'] as String,
          signature: au['signature'] as String,
          apiKey: au['apiKey'] as String,
          timestamp: au['timestamp'] as int,
          publicId: au['publicId'] as String,
          folder: au['folder'] as String? ?? 'audio',
          resourceType: au['resourceType'] as String? ?? 'video',
          file: state.audioFile!,
        );
        state = state.copyWith(uploadedCount: total);
      }

      state = state.copyWith(phase: CapturePhase.creating);
      await api.createLivingPhoto(
        frames: frameUrls,
        audioUrl: audioUrl,
        videoUrl: videoUrl,
        thumbnailUrl: thumbnailUrl,
        caption: state.caption,
        durationMs: hasVideo ? 2400 : state.frames.length * 120,
        memoryId: memoryId,
      );

      state = state.copyWith(phase: CapturePhase.done);
    } catch (e) {
      state = state.copyWith(
        phase: CapturePhase.idle,
        error: e.toString(),
      );
    }
  }
}

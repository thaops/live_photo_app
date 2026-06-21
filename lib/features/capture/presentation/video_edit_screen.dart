import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:video_thumbnail/video_thumbnail.dart';

import '../../../core/theme/app_colors.dart';

class VideoEditScreen extends StatefulWidget {
  const VideoEditScreen({super.key, required this.video});

  final File video;

  @override
  State<VideoEditScreen> createState() => _VideoEditScreenState();
}

class _VideoEditScreenState extends State<VideoEditScreen> {
  static const _clipDurationMs = 2400;
  static const _thumbnailCount = 10;
  static const _hPadding = 16.0;

  late VideoPlayerController _controller;
  bool _initialized = false;
  int _durationMs = 0;
  int _startMs = 0;

  final List<Uint8List?> _thumbnails = List.filled(_thumbnailCount, null);

  Timer? _clipTimer;

  @override
  void initState() {
    super.initState();
    _initVideo();
  }

  Future<void> _initVideo() async {
    _controller = VideoPlayerController.file(widget.video);
    await _controller.initialize();
    _durationMs = _controller.value.duration.inMilliseconds;

    if (_durationMs < _clipDurationMs) {
      _durationMs = _clipDurationMs;
    }

    _controller.setLooping(false);
    _controller.setVolume(0);

    if (mounted) {
      setState(() => _initialized = true);
      _playSegment();
      _loadThumbnails();
    }
  }

  Future<void> _loadThumbnails() async {
    final path = widget.video.path;
    for (var i = 0; i < _thumbnailCount; i++) {
      final posMs =
          ((_durationMs * i) / (_thumbnailCount - 1)).round().clamp(0, _durationMs);
      final data = await VideoThumbnail.thumbnailData(
        video: path,
        imageFormat: ImageFormat.JPEG,
        timeMs: posMs,
        quality: 50,
        maxWidth: 80,
      );
      if (mounted) {
        setState(() => _thumbnails[i] = data);
      }
    }
  }

  void _playSegment() {
    _clipTimer?.cancel();
    final start = Duration(milliseconds: _startMs);
    final clipDuration = const Duration(milliseconds: _clipDurationMs);

    _controller.seekTo(start).then((_) {
      if (!mounted) return;
      _controller.play();
      _clipTimer = Timer(clipDuration, () {
        if (!mounted) return;
        _controller.pause();
        _controller.seekTo(start).then((_) {
          if (mounted) _playSegment();
        });
      });
    });
  }

  void _onWindowDrag(DragUpdateDetails details, double timelineWidth) {
    if (_durationMs <= _clipDurationMs) return;

    final pxPerMs = timelineWidth / _durationMs;
    final deltaPx = details.delta.dx;
    final deltaMs = deltaPx / pxPerMs;

    setState(() {
      _startMs =
          (_startMs + deltaMs).round().clamp(0, _durationMs - _clipDurationMs);
    });

    _playSegment();
  }

  String _formatMs(int ms) => (ms / 1000).toStringAsFixed(1);

  @override
  void dispose() {
    _clipTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Chỉnh sửa clip'),
        leading: const BackButton(),
      ),
      body: Column(
        children: [
          _buildVideoPreview(),
          const Spacer(),
          _buildTimeline(),
          const SizedBox(height: 24),
          _buildContinueButton(),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildVideoPreview() {
    return AspectRatio(
      aspectRatio: 16 / 9,
      child: Container(
        color: Colors.black,
        child: _initialized
            ? VideoPlayer(_controller)
            : const Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              ),
      ),
    );
  }

  Widget _buildTimeline() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: _hPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Kéo để chọn đoạn 2.4s',
            style: TextStyle(
              fontSize: 13,
              color: AppColors.onSurfaceMuted,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 10),
          LayoutBuilder(
            builder: (context, constraints) {
              final timelineWidth = constraints.maxWidth;
              return _buildTimelineTrack(timelineWidth);
            },
          ),
          const SizedBox(height: 10),
          _buildTimeLabel(),
        ],
      ),
    );
  }

  Widget _buildTimelineTrack(double timelineWidth) {
    final windowWidth = _durationMs > 0
        ? (_clipDurationMs / _durationMs) * timelineWidth
        : timelineWidth;

    final windowLeft = _durationMs > 0
        ? (_startMs / _durationMs) * timelineWidth
        : 0.0;

    return SizedBox(
      height: 56,
      child: Stack(
        children: [
          _buildThumbnailStrip(timelineWidth),
          // dim outside window
          Positioned(
            left: 0,
            top: 0,
            width: windowLeft,
            height: 56,
            child: Container(color: Colors.black.withValues(alpha: 0.45)),
          ),
          Positioned(
            left: windowLeft + windowWidth,
            top: 0,
            right: 0,
            height: 56,
            child: Container(color: Colors.black.withValues(alpha: 0.45)),
          ),
          // selection window border
          Positioned(
            left: windowLeft,
            top: 0,
            width: windowWidth,
            height: 56,
            child: GestureDetector(
              onPanUpdate: (d) => _onWindowDrag(d, timelineWidth),
              child: Container(
                decoration: BoxDecoration(
                  border: Border.all(color: AppColors.primary, width: 2.5),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildThumbnailStrip(double timelineWidth) {
    return SizedBox(
      width: timelineWidth,
      height: 56,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(4),
        child: Row(
          children: List.generate(_thumbnailCount, (i) {
            final data = _thumbnails[i];
            return Expanded(
              child: data != null
                  ? Image.memory(
                      data,
                      fit: BoxFit.cover,
                      height: 56,
                    )
                  : Container(
                      color: Colors.grey[850],
                      height: 56,
                    ),
            );
          }),
        ),
      ),
    );
  }

  Widget _buildTimeLabel() {
    final endMs = (_startMs + _clipDurationMs).clamp(0, _durationMs);
    return Text(
      'Bắt đầu: ${_formatMs(_startMs)}s  →  Kết thúc: ${_formatMs(endMs)}s',
      style: const TextStyle(
        fontSize: 12,
        color: AppColors.onSurfaceMuted,
      ),
    );
  }

  Widget _buildContinueButton() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: _hPadding),
      child: SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          onPressed: _initialized
              ? () => Navigator.of(context).pop(_startMs)
              : null,
          child: const Text(
            'Tiếp tục →',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
        ),
      ),
    );
  }
}

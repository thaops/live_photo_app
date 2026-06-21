import 'dart:async';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:video_player/video_player.dart';
import 'package:visibility_detector/visibility_detector.dart';
import '../../core/theme/app_colors.dart';
import '../providers/session_provider.dart';

class LivingFramePlayer extends ConsumerStatefulWidget {
  const LivingFramePlayer({
    super.key,
    required this.photoId,
    required this.frames,
    required this.durationMs,
    this.audioUrl,
    this.videoUrl,
    this.thumbnailUrl,
    this.autoPlay = true,
    this.isActive = true,
    this.replayOnReactivate = false,
    this.aspectRatio = 9 / 16,
    this.sizeFactor = 1.0,
  });

  final String photoId;
  final List<String> frames;
  final int durationMs;
  final String? audioUrl;
  final String? videoUrl;
  final String? thumbnailUrl;
  final bool autoPlay;

  /// In a paged feed, only the active page should play. When false the player
  /// stays static (last frame / thumbnail). Default true keeps old callsites safe.
  final bool isActive;

  /// Paged-feed (Locket-style) behaviour: replay from the start every time the
  /// page becomes active again. When true the global `sessionPlayedProvider`
  /// gate is bypassed and the local play-once guard is reset on deactivation.
  /// Default false keeps non-paged callsites at "play once" semantics.
  final bool replayOnReactivate;
  final double aspectRatio;

  /// Width fraction of the media inside the player. 1.0 = full width.
  /// Feed uses 0.8 so the thumbnail sits centred with margin showing surface.
  final double sizeFactor;

  @override
  ConsumerState<LivingFramePlayer> createState() => _LivingFramePlayerState();
}

class _LivingFramePlayerState extends ConsumerState<LivingFramePlayer> {
  int _currentFrame = 0;
  bool _isPlaying = false;

  // Local guard: once set, never auto-play again even if scrolled away then back
  bool _hasPlayedThisSession = false;

  bool _precached = false;
  bool _audioReady = false;

  VideoPlayerController? _audioCtrl;
  VoidCallback? _audioListener; // stored so we can removeListener cleanly
  Timer? _fallbackTimer;        // used when no audio

  // ─── Real-video mode (videoUrl != null) ──────────────────────────────────────
  VideoPlayerController? _videoCtrl;
  bool _videoReady = false;
  bool _videoEnded = false; // true once the clip played through and paused

  // End-detection tolerance: position rarely lands exactly on duration.
  static const Duration _endEpsilon = Duration(milliseconds: 80);

  // Single source of truth for "already auto-played once this session".
  // Centralised so the replay-on-return behaviour can be toggled later.
  bool get _alreadyPlayed => _hasPlayedThisSession;
  void _markPlayed() => _hasPlayedThisSession = true;

  // Captured once per widget config; recomputed on didUpdateWidget.
  late bool _isVideoMode = _computeVideoMode();

  bool _computeVideoMode() =>
      widget.videoUrl != null && widget.videoUrl!.isNotEmpty;

  // freeze at 90% of total frames — guard empty list (avoid clamp(0, -1))
  int get _heroFrame {
    if (widget.frames.isEmpty) return 0;
    return (widget.frames.length * 0.9)
        .floor()
        .clamp(0, widget.frames.length - 1);
  }

  // freeze at 90% of total duration
  Duration get _freezeTime =>
      Duration(milliseconds: (widget.durationMs * 0.9).round());

  // fallback interval when no audio: spread all frames to heroFrame evenly
  int get _fallbackIntervalMs {
    final hero = _heroFrame;
    if (hero == 0) return widget.durationMs;
    return (widget.durationMs * 0.9 / hero).round();
  }

  // ─── Lifecycle ──────────────────────────────────────────────────────────────

  @override
  void initState() {
    super.initState();
    if (_isVideoMode) {
      _initVideo();
    } else {
      _precacheFrames();
      _initAudio();
    }
  }

  @override
  void didUpdateWidget(covariant LivingFramePlayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    final wasVideo = _isVideoMode;
    final nowVideo = _computeVideoMode();
    // Re-init only when the source actually changes (mode flip or new url).
    if (wasVideo != nowVideo || oldWidget.videoUrl != widget.videoUrl) {
      _teardownControllers();
      _precached = false;
      _audioReady = false;
      _videoReady = false;
      _videoEnded = false;
      _isPlaying = false;
      _currentFrame = 0;
      _hasPlayedThisSession = false;
      _isVideoMode = nowVideo;
      if (nowVideo) {
        _initVideo();
      } else {
        _precacheFrames();
        _initAudio();
      }
      return;
    }

    // Paged-feed activation toggle (source unchanged).
    if (oldWidget.isActive != widget.isActive && !widget.isActive) {
      // Leaving the active page → pause and rest on the static last frame.
      _cleanup();
      _videoCtrl?.pause();
      // Leaving active → never considered playing, regardless of replay mode.
      _isPlaying = false;
      if (widget.replayOnReactivate) {
        // Reset the LOCAL play-once guard so the next activation replays from
        // the start. Does not touch sessionPlayedProvider (bypassed in this
        // mode anyway). _videoEnded reset so the clip restarts cleanly.
        _hasPlayedThisSession = false;
        _videoEnded = false;
        _currentFrame = 0;
      }
      if (mounted) setState(() {});
    }
    // When isActive flips back to true, VisibilityDetector re-triggers play
    // (subject to the guard, which has been reset above in replay mode), so no
    // explicit action is needed here.
  }

  @override
  void dispose() {
    _teardownControllers();
    super.dispose();
  }

  /// Stop listeners/timers, then release BOTH native controllers in order.
  void _teardownControllers() {
    _cleanup();
    _audioCtrl?.dispose();
    _audioCtrl = null;
    if (_videoCtrl != null) {
      _videoCtrl!.removeListener(_onVideoTick);
      _videoCtrl!.dispose();
      _videoCtrl = null;
    }
  }

  // ─── Setup ──────────────────────────────────────────────────────────────────

  Future<void> _precacheFrames() async {
    try {
      for (final url in widget.frames) {
        if (!mounted) return;
        // One failed frame must not lock the UI forever.
        try {
          await precacheImage(CachedNetworkImageProvider(url), context);
        } catch (_) {}
      }
    } finally {
      if (mounted) setState(() => _precached = true);
    }
  }

  Future<void> _initAudio() async {
    final url = widget.audioUrl;
    if (url == null || url.isEmpty) {
      if (mounted) setState(() => _audioReady = true);
      return;
    }
    try {
      _audioCtrl = VideoPlayerController.networkUrl(Uri.parse(url));
      await _audioCtrl!.initialize();
      _audioCtrl!.setVolume(1);
    } catch (_) {
      // Audio init failed → fall back to timer-driven playback.
      _audioCtrl?.dispose();
      _audioCtrl = null;
    } finally {
      if (mounted) setState(() => _audioReady = true);
    }
  }

  // ─── Real-video setup ────────────────────────────────────────────────────────

  Future<void> _initVideo() async {
    final url = widget.videoUrl!;
    try {
      _videoCtrl = VideoPlayerController.networkUrl(Uri.parse(url));
      await _videoCtrl!.initialize();
      _videoCtrl!.setLooping(false); // iOS Live Photo: play once, then freeze
      _videoCtrl!.setVolume(1);
      _videoCtrl!.addListener(_onVideoTick);
      if (mounted) {
        // Do NOT auto-play here — playback is triggered by VisibilityDetector
        // once the player is actually on screen and active.
        setState(() => _videoReady = true);
      }
    } catch (_) {
      _videoCtrl?.dispose();
      _videoCtrl = null;
      if (mounted) setState(() => _videoReady = true); // show thumbnail fallback
    }
  }

  void _onVideoTick() {
    if (!mounted || _videoCtrl == null) return;
    final ctrl = _videoCtrl;
    if (ctrl != null && ctrl.value.isInitialized && !_videoEnded) {
      final pos = ctrl.value.position;
      final dur = ctrl.value.duration;
      // Reached the end → pause and hold the last frame (no loop).
      if (dur > Duration.zero && pos >= dur - _endEpsilon) {
        _videoEnded = true;
        ctrl.pause();
      }
    }
    setState(() {}); // reflect play/pause + buffering + ended state
  }

  // ─── Playback ────────────────────────────────────────────────────────────────

  /// Primary play path.
  /// • With audio: video position drives frame index + freeze detection.
  /// • Without audio: Timer.periodic with corrected interval.
  void _play() {
    if (_isPlaying || widget.frames.isEmpty) return;
    setState(() {
      _isPlaying = true;
      _currentFrame = 0;
    });

    if (_audioCtrl != null) {
      _playWithAudio();
    } else {
      _playWithTimer();
    }
  }

  /// Video position is the source of truth for both frame index and freeze point.
  void _playWithAudio() {
    final ctrl = _audioCtrl!;
    final freezeTime = _freezeTime;
    final heroFrame = _heroFrame;
    final totalFrames = widget.frames.length;
    final totalMs = widget.durationMs;

    _removeAudioListener(); // detach any stale listener before re-attaching
    ctrl.seekTo(Duration.zero);

    _audioListener = () {
      if (!mounted) return;
      final pos = ctrl.value.position;

      // Freeze at 90% of duration
      if (pos >= freezeTime) {
        _removeAudioListener();
        ctrl.pause();
        if (mounted) {
          setState(() {
            _currentFrame = heroFrame;
            _isPlaying = false;
          });
        }
        return;
      }

      // Frame index derived from video position:
      // frame = floor(pos / totalDuration * frameCount)
      final frame = (pos.inMilliseconds / totalMs * totalFrames)
          .floor()
          .clamp(0, totalFrames - 1);
      setState(() => _currentFrame = frame);
    };

    ctrl.addListener(_audioListener!);
    ctrl.play();
  }

  /// Fallback when no audio: Timer with interval = (durationMs * 0.9) / heroFrame
  /// so that all frames finish exactly at freezeTime.
  void _playWithTimer() {
    final heroFrame = _heroFrame;
    final interval = Duration(milliseconds: _fallbackIntervalMs);
    int frame = 0;

    _fallbackTimer?.cancel();
    _fallbackTimer = Timer.periodic(interval, (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      frame++;
      if (frame >= heroFrame) {
        timer.cancel();
        setState(() {
          _currentFrame = heroFrame;
          _isPlaying = false;
        });
      } else {
        setState(() => _currentFrame = frame);
      }
    });
  }

  /// Replay — cancel current, reset, play once.
  void _replay() {
    _cleanup();
    if (mounted) {
      setState(() {
        _isPlaying = false;
        _currentFrame = 0;
      });
    }
    Future.microtask(_play);
  }

  void _cleanup() {
    _removeAudioListener();
    _audioCtrl?.pause();
    _fallbackTimer?.cancel();
    _fallbackTimer = null;
    // Defensive: ensure video is always paused on cleanup (pause is idempotent),
    // independent of the caller.
    _videoCtrl?.pause();
  }

  void _removeAudioListener() {
    if (_audioListener != null) {
      _audioCtrl?.removeListener(_audioListener!);
      _audioListener = null;
    }
  }

  // ─── Visibility ──────────────────────────────────────────────────────────────

  void _onVisibilityChanged(VisibilityInfo info) {
    if (!widget.autoPlay || !widget.isActive) return;
    if (_alreadyPlayed) return; // play-once guard — no re-trigger on scroll
    if (info.visibleFraction < 0.7) return;

    // Paged feed wants replay each time the page is active → skip the global
    // "played this session" gate. Non-paged callsites keep play-once semantics.
    if (!widget.replayOnReactivate) {
      final globallyPlayed =
          ref.read(sessionPlayedProvider).contains(widget.photoId);
      if (globallyPlayed) return;
    }

    void markGlobal() {
      if (!widget.replayOnReactivate) {
        ref.read(sessionPlayedProvider.notifier).markPlayed(widget.photoId);
      }
    }

    if (_isVideoMode) {
      final ctrl = _videoCtrl;
      if (!_videoReady || ctrl == null || !ctrl.value.isInitialized) return;
      if (ctrl.value.isPlaying) return;
      _markPlayed();
      markGlobal();
      _videoEnded = false;
      ctrl.seekTo(Duration.zero);
      ctrl.play();
    } else {
      if (!_precached || !_audioReady || _isPlaying) return;
      _markPlayed();
      markGlobal();
      _play();
    }
  }

  // ─── Build ───────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Center(
      child: FractionallySizedBox(
        widthFactor: widget.sizeFactor,
        child: AspectRatio(
          aspectRatio: widget.aspectRatio,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: _isVideoMode ? _buildVideo() : _buildFrames(),
          ),
        ),
      ),
    );
  }

  // ─── Real video ──────────────────────────────────────────────────────────────

  Widget _buildVideo() {
    final ctrl = _videoCtrl;
    if (!_videoReady) return const _LoadingOverlay();
    if (ctrl == null || !ctrl.value.isInitialized) {
      // init failed → thumbnail fallback
      return _FrameView(url: widget.thumbnailUrl);
    }
    return VisibilityDetector(
      key: Key('live-video-${widget.photoId}'),
      onVisibilityChanged: _onVisibilityChanged,
      child: GestureDetector(
        onTap: () => _onVideoTap(ctrl),
        child: Stack(
          fit: StackFit.expand,
          children: [
            RepaintBoundary(
              child: FittedBox(
                fit: BoxFit.cover,
                clipBehavior: Clip.hardEdge,
                child: SizedBox(
                  width: ctrl.value.size.width,
                  height: ctrl.value.size.height,
                  child: VideoPlayer(ctrl),
                ),
              ),
            ),
            if (!ctrl.value.isPlaying && !_videoEnded)
              const Center(
                child: Icon(Icons.play_arrow_rounded,
                    color: Colors.white70, size: 48),
              ),
          ],
        ),
      ),
    );
  }

  /// Tap behaviour:
  /// • ended  → replay from start
  /// • playing → pause
  /// • paused mid-clip → resume
  void _onVideoTap(VideoPlayerController ctrl) {
    if (_videoEnded) {
      _videoEnded = false;
      ctrl.seekTo(Duration.zero);
      ctrl.play();
    } else if (ctrl.value.isPlaying) {
      ctrl.pause();
    } else {
      ctrl.play();
    }
  }

  // ─── Frame animation (photo mode) ────────────────────────────────────────────

  Widget _buildFrames() {
    final frameUrl = widget.frames.isEmpty
        ? null
        : widget.frames[_currentFrame.clamp(0, widget.frames.length - 1)];

    return VisibilityDetector(
      key: Key('live-photo-${widget.photoId}'),
      onVisibilityChanged: _onVisibilityChanged,
      child: GestureDetector(
        onTap: _replay,
        child: Stack(
          fit: StackFit.expand,
          children: [
            _FrameView(url: frameUrl ?? widget.thumbnailUrl),
            if (!_precached) const _LoadingOverlay(),
          ],
        ),
      ),
    );
  }
}

// ─── Sub-widgets ──────────────────────────────────────────────────────────────

class _FrameView extends StatelessWidget {
  const _FrameView({this.url});
  final String? url;

  @override
  Widget build(BuildContext context) {
    if (url == null || url!.isEmpty) {
      return const ColoredBox(color: AppColors.surfaceVariant);
    }
    return CachedNetworkImage(
      imageUrl: url!,
      fit: BoxFit.cover,
      fadeInDuration: Duration.zero,
      placeholder: (_, _) => const ColoredBox(color: AppColors.surfaceVariant),
      errorWidget: (_, _, _) => const ColoredBox(color: AppColors.surfaceVariant),
    );
  }
}

class _LoadingOverlay extends StatelessWidget {
  const _LoadingOverlay();

  @override
  Widget build(BuildContext context) {
    return const ColoredBox(
      color: AppColors.surfaceVariant,
      child: Center(
        child: SizedBox(
          width: 24,
          height: 24,
          child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary),
        ),
      ),
    );
  }
}


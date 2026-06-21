import 'dart:io';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:video_thumbnail/video_thumbnail.dart' as vt;
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/error_view.dart';
import '../../capture/domain/capture_provider.dart';
import '../domain/feed_provider.dart';
import '../../capture/domain/video_processor.dart';
import '../../capture/presentation/video_edit_screen.dart';
import 'widgets/feed_item.dart';

class FeedScreen extends ConsumerStatefulWidget {
  const FeedScreen({super.key});
  @override
  ConsumerState<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends ConsumerState<FeedScreen> {
  late final PageController _pageController;
  int _activePage = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onPageChanged(int i) {
    setState(() => _activePage = i);
    // Page 0 is the camera; posts start at index 1.
    final postIndex = i - 1;
    if (postIndex < 0) return;
    // Prefetch next page worth of posts before reaching the end.
    // Read the live state inside the callback — itemCount captured at build
    // time can be stale if displayItems changed mid-scroll.
    final feed = ref.read(feedNotifierProvider);
    final selectedFriend = ref.read(selectedFriendFilterProvider);
    if (selectedFriend != null) return; // pagination only for unfiltered feed
    if (feed.hasMore && !feed.loadingMore && postIndex >= feed.items.length - 2) {
      ref.read(feedNotifierProvider.notifier).loadMore();
    }
  }

  @override
  Widget build(BuildContext context) {
    final feed = ref.watch(feedNotifierProvider);
    final selectedFriend = ref.watch(selectedFriendFilterProvider);

    final displayItems = selectedFriend == null
        ? feed.items
        : feed.items.where((p) => p.owner.id == selectedFriend).toList();

    // Page 0 = camera, pages 1..N = feed posts (one post per screen).
    // When there are no posts, page 1 shows the loading/error/empty state so
    // the camera (page 0) always stays reachable by scrolling.
    final hasPosts = displayItems.isNotEmpty;
    final pageCount = hasPosts ? displayItems.length + 1 : 2;

    final showBottomControls = _activePage > 0;

    return Scaffold(
      backgroundColor: AppColors.darkBg,
      body: Stack(
        children: [
          // ── Layer 1: vertical feed (page 0 camera, 1..N posts) ──────────
          PageView.builder(
            scrollDirection: Axis.vertical,
            controller: _pageController,
            physics: const PageScrollPhysics(),
            itemCount: pageCount,
            onPageChanged: _onPageChanged,
            itemBuilder: (context, index) {
              if (index == 0) {
                return _CameraPage(isActive: _activePage == 0);
              }
              if (!hasPosts) {
                return _FeedStatePage(
                    feed: feed, selectedFriend: selectedFriend);
              }
              final postIndex = index - 1;
              final photo = displayItems[postIndex];
              return FeedItem(photo: photo, isActive: _activePage == index);
            },
          ),

          // ── Layer 2: persistent top bar (always visible) ────────────────
          const Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(bottom: false, child: FeedTopBar()),
          ),

          // ── Layer 3: bottom controls (only on post pages) ───────────────
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: SafeArea(
              top: false,
              child: AnimatedSlide(
                offset:
                    showBottomControls ? Offset.zero : const Offset(0, 1.5),
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeOut,
                child: AnimatedOpacity(
                  opacity: showBottomControls ? 1 : 0,
                  duration: const Duration(milliseconds: 200),
                  child: IgnorePointer(
                    ignoring: !showBottomControls,
                    child: _FeedBottomControls(
                      onCamera: () => _pageController.animateToPage(
                        0,
                        duration: const Duration(milliseconds: 350),
                        curve: Curves.easeInOutCubic,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Bottom controls: calendar · camera (scroll up) · create live photo ───────

class _FeedBottomControls extends StatelessWidget {
  const _FeedBottomControls({required this.onCamera});

  final VoidCallback onCamera;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(40, 0, 40, 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _CircleIconButton(
            icon: Icons.calendar_today_outlined,
            onTap: () => context.go('/calendar'),
          ),
          GestureDetector(
            onTap: onCamera,
            child: Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppColors.cameraAccent,
                    AppColors.cameraAccentSoft,
                  ],
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.cameraAccent.withValues(alpha: 0.35),
                    blurRadius: 18,
                    spreadRadius: 1,
                  ),
                ],
              ),
              child: const Icon(Icons.photo_camera_rounded,
                  color: AppColors.onDark, size: 30),
            ),
          ),
          _CircleIconButton(
            icon: Icons.auto_awesome,
            onTap: () => context.push('/capture'),
          ),
        ],
      ),
    );
  }
}

// ── Camera page (page 0 of the vertical feed PageView) ──────────────────────

class _CameraPage extends ConsumerStatefulWidget {
  const _CameraPage({required this.isActive});

  /// True when the camera page is the currently visible page. The camera
  /// controller is only initialized while active and disposed when scrolled
  /// away, so it never leaks or holds the sensor in the background.
  final bool isActive;

  @override
  ConsumerState<_CameraPage> createState() => _CameraPageState();
}

class _CameraPageState extends ConsumerState<_CameraPage>
    with WidgetsBindingObserver {
  CameraController? _cam;
  bool _camReady = false;
  bool _isFront = true;
  bool _isCapturing = false;
  bool _permissionDenied = false;
  bool _initInProgress = false;
  String? _camError;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (widget.isActive) _initCamera(front: true);
  }

  @override
  void didUpdateWidget(_CameraPage old) {
    super.didUpdateWidget(old);
    if (widget.isActive && !old.isActive) {
      // Scrolled back onto the camera page → re-acquire the sensor.
      _initCamera(front: _isFront);
    } else if (!widget.isActive && old.isActive) {
      // Scrolled away → release the camera so it doesn't run in background.
      _cam?.dispose();
      _cam = null;
      if (mounted) setState(() => _camReady = false);
    }
  }

  Future<void> _initCamera({bool front = true}) async {
    if (_initInProgress) return;
    _initInProgress = true;
    if (!mounted) {
      _initInProgress = false;
      return;
    }
    await _cam?.dispose();
    if (!mounted) {
      _initInProgress = false;
      return;
    }
    setState(() {
      _camReady = false;
      _isFront = front;
      _camError = null;
      _permissionDenied = false;
    });
    try {
      final statuses = await [
        Permission.camera,
        Permission.microphone,
      ].request();
      final granted = (statuses[Permission.camera]?.isGranted ?? false) &&
          (statuses[Permission.microphone]?.isGranted ?? false);
      if (!granted) {
        if (mounted) setState(() => _permissionDenied = true);
        return;
      }

      final cameras = await availableCameras();
      if (!mounted) return;
      if (cameras.isEmpty) {
        if (mounted) setState(() => _camError = 'No camera available');
        return;
      }
      final dir = front ? CameraLensDirection.front : CameraLensDirection.back;
      final cam = cameras.firstWhere(
        (c) => c.lensDirection == dir,
        orElse: () => cameras.first,
      );
      _cam = CameraController(
        cam,
        ResolutionPreset.high,
        enableAudio: true,
        imageFormatGroup: ImageFormatGroup.jpeg,
      );
      await _cam!.initialize();
      if (mounted) setState(() => _camReady = true);
    } catch (e, st) {
      debugPrint('Camera init failed: $e\n$st');
      if (mounted) setState(() => _camError = 'Camera unavailable');
    } finally {
      _initInProgress = false;
    }
  }

  Future<void> _openSettings() async {
    await openAppSettings();
    if (!mounted) return;
  }

  // Tap một lần → record 2.4s rồi tự dừng
  Future<void> _record() async {
    if (!_camReady || _cam == null || _isCapturing) return;
    if (_cam == null || !_cam!.value.isInitialized) return;
    HapticFeedback.mediumImpact();
    setState(() => _isCapturing = true);
    try {
      // Controller may have been disposed between the guard above and here.
      if (_cam?.value.isInitialized != true) {
        if (mounted) setState(() => _isCapturing = false);
        return;
      }
      await _cam!.startVideoRecording();
      await Future.delayed(const Duration(milliseconds: 2400));
      final xFile = await _cam!.stopVideoRecording();
      if (!mounted) return;
      setState(() => _isCapturing = false);

      final videoFile = File(xFile.path);
      final tmpDir = await getTemporaryDirectory();
      final thumbPath = await vt.VideoThumbnail.thumbnailFile(
        video: xFile.path,
        thumbnailPath: tmpDir.path,
        imageFormat: vt.ImageFormat.JPEG,
        quality: 85,
      );
      if (!mounted || thumbPath == null) return;

      ref.read(captureNotifierProvider.notifier).reset();
      ref.read(captureNotifierProvider.notifier)
          .setVideoClip(videoFile, File(thumbPath));

      await showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (_) => const _UploadSheet(),
      ).whenComplete(
        () => ref.read(captureNotifierProvider.notifier).reset(),
      );
    } catch (e, st) {
      debugPrint('Record failed: $e\n$st');
    } finally {
      if (mounted && _isCapturing) setState(() => _isCapturing = false);
    }
  }

  Future<void> _pickFromGallery() async {
    if (!mounted) return;

    final choice = await showModalBottomSheet<String>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 12),
            Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.divider,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Chọn ảnh'),
              onTap: () => Navigator.pop(ctx, 'photo'),
            ),
            ListTile(
              leading: const Icon(Icons.videocam_outlined),
              title: const Text('Chọn video'),
              onTap: () => Navigator.pop(ctx, 'video'),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );

    if (choice == null || !mounted) return;

    if (choice == 'photo') {
      final files = await ImagePicker().pickMultiImage(limit: 60);
      if (files.isEmpty || !mounted) return;

      ref.read(captureNotifierProvider.notifier).reset();
      for (final f in files) {
        ref.read(captureNotifierProvider.notifier).addFrame(File(f.path));
      }

      await showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (_) => const _UploadSheet(),
      ).whenComplete(
        () => ref.read(captureNotifierProvider.notifier).reset(),
      );
    } else {
      final xFile = await ImagePicker().pickVideo(source: ImageSource.gallery);
      if (xFile == null || !mounted) return;

      final startMs = await Navigator.push<int>(
        context,
        MaterialPageRoute(
          builder: (_) => VideoEditScreen(video: File(xFile.path)),
        ),
      );
      if (startMs == null || !mounted) return;

      // Process video: trim 2.4s + extract cover
      final result =
          await VideoProcessor.process(File(xFile.path), startMs);
      if (!mounted) return;

      ref.read(captureNotifierProvider.notifier).reset();
      ref
          .read(captureNotifierProvider.notifier)
          .setVideoClip(result.clip, result.cover);

      await showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (_) => const _UploadSheet(),
      ).whenComplete(
        () => ref.read(captureNotifierProvider.notifier).reset(),
      );
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive) {
      if (_cam == null || !_cam!.value.isInitialized) return;
      _cam!.dispose();
      _cam = null;
      if (mounted) setState(() => _camReady = false);
    } else if (state == AppLifecycleState.resumed) {
      if (widget.isActive) _initCamera(front: _isFront);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _cam?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.darkBg,
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const Spacer(flex: 1),

            // ── Large square 1:1 viewfinder (matches feed media) ──────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: AspectRatio(
                aspectRatio: 1,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(28),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      if (_camReady && _cam != null)
                        _SquareCameraPreview(controller: _cam!)
                      else if (_permissionDenied)
                        _CameraPlaceholder(
                          icon: Icons.no_photography_outlined,
                          message: 'Camera & microphone permission '
                              'is required',
                          actionLabel: 'Open Settings',
                          onAction: _openSettings,
                        )
                      else if (_camError != null)
                        _CameraPlaceholder(
                          icon: Icons.error_outline,
                          message: _camError!,
                          actionLabel: 'Retry',
                          onAction: () => _initCamera(front: _isFront),
                        )
                      else
                        const ColoredBox(
                          color: AppColors.darkSurface,
                          child: Center(
                            child: Icon(Icons.camera_alt_outlined,
                                size: 56, color: AppColors.onDarkMuted),
                          ),
                        ),

                      // Overlay recording
                      if (_isCapturing)
                        Positioned(
                          top: 12,
                          right: 12,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppColors.error,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.circle,
                                    color: AppColors.onDark, size: 8),
                                SizedBox(width: 4),
                                Text('REC',
                                    style: TextStyle(
                                        color: AppColors.onDark,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700)),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),

            const Spacer(flex: 1),

            // Controls
            _CameraControls(
              isCapturing: _isCapturing,
              isFront: _isFront,
              onShutter: _record,
              onGallery: _pickFromGallery,
              onFlip: () => _initCamera(front: !_isFront),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

// ── Feed state page (loading / error / empty) ────────────────────────────────

class _FeedStatePage extends ConsumerWidget {
  const _FeedStatePage({required this.feed, required this.selectedFriend});

  final FeedState feed;
  final String? selectedFriend;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final Widget child;
    if (feed.loading) {
      child = const CircularProgressIndicator();
    } else if (feed.error != null) {
      child = ErrorView(
        message: feed.error!,
        onRetry: () => ref.read(feedNotifierProvider.notifier).loadFeed(),
      );
    } else {
      child = Text(
        selectedFriend != null
            ? 'Bạn này chưa đăng gì'
            : 'Chưa có bài đăng nào từ bạn bè',
        textAlign: TextAlign.center,
        style: const TextStyle(color: AppColors.onDarkMuted),
      );
    }
    return ColoredBox(
      color: AppColors.darkBg,
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Center(child: child),
      ),
    );
  }
}

// ── Camera controls bottom bar ────────────────────────────────────────────────

class _CameraControls extends StatefulWidget {
  const _CameraControls({
    required this.isCapturing,
    required this.isFront,
    required this.onShutter,
    required this.onGallery,
    required this.onFlip,
  });

  final bool isCapturing;
  final bool isFront;
  final VoidCallback onShutter;
  final VoidCallback onGallery;
  final VoidCallback onFlip;

  @override
  State<_CameraControls> createState() => _CameraControlsState();
}

class _CameraControlsState extends State<_CameraControls>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    );
    if (widget.isCapturing) _pulse.repeat(reverse: true);
  }

  @override
  void didUpdateWidget(_CameraControls old) {
    super.didUpdateWidget(old);
    if (widget.isCapturing && !_pulse.isAnimating) {
      _pulse.repeat(reverse: true);
    } else if (!widget.isCapturing && _pulse.isAnimating) {
      _pulse.stop();
      _pulse.value = 0;
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final recording = widget.isCapturing;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          _CircleIconButton(
            icon: Icons.photo_library_outlined,
            onTap: widget.onGallery,
          ),

          // Shutter (Locket signature) — tap once → record 2.4s auto.
          // Idle: white core + gradient cam→vàng ring with a gap + warm glow.
          // Recording: core shrinks into a rounded error button that pulses.
          GestureDetector(
            onTap: recording ? null : widget.onShutter,
            child: AnimatedScale(
              scale: recording ? 0.92 : 1.0,
              duration: const Duration(milliseconds: 120),
              child: Container(
                width: 76,
                height: 76,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      AppColors.cameraAccent,
                      AppColors.cameraAccentSoft,
                    ],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.cameraAccent.withValues(alpha: 0.35),
                      blurRadius: 18,
                      spreadRadius: 1,
                    ),
                  ],
                ),
                // Ring thickness ~3px.
                padding: const EdgeInsets.all(3),
                child: DecoratedBox(
                  // Gap between ring and core → background bleeds through.
                  decoration: const BoxDecoration(
                    color: AppColors.darkBg,
                    shape: BoxShape.circle,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(4),
                    child: AnimatedBuilder(
                      animation: _pulse,
                      builder: (context, _) {
                        final t = recording ? _pulse.value : 0.0;
                        return AnimatedContainer(
                          duration: const Duration(milliseconds: 150),
                          decoration: BoxDecoration(
                            color:
                                recording ? AppColors.error : AppColors.onDark,
                            shape: recording
                                ? BoxShape.rectangle
                                : BoxShape.circle,
                            borderRadius:
                                recording ? BorderRadius.circular(10) : null,
                            boxShadow: recording
                                ? [
                                    BoxShadow(
                                      color: AppColors.error.withValues(
                                        alpha: 0.35 + 0.35 * t,
                                      ),
                                      blurRadius: 6 + 10 * t,
                                      spreadRadius: 1 + 3 * t,
                                    ),
                                  ]
                                : null,
                          ),
                          margin: EdgeInsets.all(recording ? 16 : 0),
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
          ),

          _CircleIconButton(
            icon: Icons.flip_camera_ios_outlined,
            onTap: widget.onFlip,
          ),
        ],
      ),
    );
  }
}

// ── Circular icon button (gallery / flip) ─────────────────────────────────────

class _CircleIconButton extends StatelessWidget {
  const _CircleIconButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 52,
        height: 52,
        decoration: BoxDecoration(
          color: AppColors.darkSurface,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.glassBorder),
        ),
        child: Icon(icon, color: AppColors.onDark, size: 26),
      ),
    );
  }
}

// ── Upload sheet (inline sau khi chụp) ───────────────────────────────────────

class _UploadSheet extends ConsumerStatefulWidget {
  const _UploadSheet();
  @override
  ConsumerState<_UploadSheet> createState() => _UploadSheetState();
}

class _UploadSheetState extends ConsumerState<_UploadSheet> {
  final _captionCtrl = TextEditingController();

  @override
  void dispose() {
    _captionCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(captureNotifierProvider);
    final bottom = MediaQuery.paddingOf(context).bottom;

    ref.listen(captureNotifierProvider, (_, next) {
      if (next.success) {
        Navigator.pop(context);
        ref.read(captureNotifierProvider.notifier).reset();
        ref.read(feedNotifierProvider.notifier).loadFeed();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Đã đăng thành công!')),
        );
      }
    });

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.only(
        bottom: MediaQuery.viewInsetsOf(context).bottom + bottom + 12,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Handle
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                    color: AppColors.divider,
                    borderRadius: BorderRadius.circular(2)),
              ),
            ),
          ),

          const Padding(
            padding: EdgeInsets.fromLTRB(20, 0, 20, 12),
            child: Text('Xem trước',
                style:
                    TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          ),

          // Frame strip
          if (state.frames.isNotEmpty)
            SizedBox(
              height: 80,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: state.frames.length,
                separatorBuilder: (_, _) => const SizedBox(width: 6),
                itemBuilder: (_, i) => ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.file(
                    state.frames[i],
                    width: 60,
                    height: 80,
                    fit: BoxFit.cover,
                    errorBuilder: (ctx, e, st) => Container(
                      width: 60,
                      height: 80,
                      color: AppColors.surfaceVariant,
                      child: const Icon(Icons.image_outlined,
                          color: AppColors.onSurfaceMuted),
                    ),
                  ),
                ),
              ),
            ),

          const SizedBox(height: 16),

          // Caption
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: TextField(
              controller: _captionCtrl,
              onChanged:
                  ref.read(captureNotifierProvider.notifier).setCaption,
              decoration: InputDecoration(
                hintText: 'Thêm mô tả...',
                filled: true,
                fillColor: AppColors.surfaceVariant,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14, vertical: 12),
              ),
              maxLines: 2,
              minLines: 1,
            ),
          ),

          const SizedBox(height: 12),

          // Error
          if (state.error != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Text(state.error!,
                  style:
                      const TextStyle(color: Colors.red, fontSize: 12)),
            ),

          // Button
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  minimumSize: const Size.fromHeight(50),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
                onPressed: state.loading
                    ? null
                    : () {
                        ref
                            .read(captureNotifierProvider.notifier)
                            .upload();
                      },
                child: state.loading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white),
                      )
                    : Text(
                        state.phase == CapturePhase.uploading
                            ? 'Đang tải ${state.uploadedCount}/${state.totalCount}...'
                            : state.phase == CapturePhase.creating
                                ? 'Đang lưu...'
                                : 'Đăng',
                        style: const TextStyle(
                            fontSize: 15, fontWeight: FontWeight.w600),
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Square camera preview (crop center 1:1) ────────────────────────────────

class _SquareCameraPreview extends StatelessWidget {
  const _SquareCameraPreview({required this.controller});
  final CameraController controller;

  @override
  Widget build(BuildContext context) {
    final size = controller.value.previewSize ?? const Size(1, 1);
    return ClipRect(
      child: FittedBox(
        fit: BoxFit.cover,
        clipBehavior: Clip.hardEdge,
        child: SizedBox(
          width: size.height, // đảo về portrait — PIXEL thật
          height: size.width,
          child: CameraPreview(controller),
        ),
      ),
    );
  }
}

class _CameraPlaceholder extends StatelessWidget {
  const _CameraPlaceholder({
    required this.icon,
    required this.message,
    required this.actionLabel,
    required this.onAction,
  });

  final IconData icon;
  final String message;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48, color: Colors.white54),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white70, fontSize: 14),
            ),
            const SizedBox(height: 16),
            TextButton(
              onPressed: onAction,
              style: TextButton.styleFrom(
                foregroundColor: Colors.white,
                backgroundColor: AppColors.primary,
                padding: const EdgeInsets.symmetric(
                    horizontal: 20, vertical: 10),
              ),
              child: Text(actionLabel),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/living_frame_player.dart';
import '../../feed/domain/feed_model.dart';

/// Full-screen vertical story of all moments captured on a given day.
/// Newest first. These are the user's own photos — no reply / audience UI.
class DayStoryScreen extends StatelessWidget {
  const DayStoryScreen({super.key, required this.photos, required this.day});

  final List<LivingPhoto> photos;
  final DateTime day;

  @override
  Widget build(BuildContext context) {
    final sorted = [...photos]
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    final dayLabel = DateFormat('d MMM', 'vi').format(day);
    final width = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: AppColors.darkBg,
      body: SafeArea(
        child: Stack(
          children: [
            PageView.builder(
              scrollDirection: Axis.vertical,
              physics: const PageScrollPhysics(),
              itemCount: sorted.length,
              itemBuilder: (_, i) => _StoryPage(photo: sorted[i], width: width),
            ),
            _TopBar(label: _capitalize(dayLabel)),
          ],
        ),
      ),
    );
  }

  String _capitalize(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
}

class _StoryPage extends StatelessWidget {
  const _StoryPage({required this.photo, required this.width});

  final LivingPhoto photo;
  final double width;

  @override
  Widget build(BuildContext context) {
    final caption = photo.caption;
    final timeLabel =
        DateFormat('HH:mm · d MMM', 'vi').format(photo.createdAt);

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(28),
            child: SizedBox(
              width: width - 32,
              child: LivingFramePlayer(
                photoId: photo.id,
                frames: photo.frames,
                durationMs: photo.durationMs,
                audioUrl: photo.audioUrl,
                videoUrl: photo.videoUrl,
                thumbnailUrl: photo.thumbnailUrl,
                aspectRatio: 1,
                sizeFactor: 1.0,
              ),
            ),
          ),
          if (caption != null && caption.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text(
              caption,
              style: const TextStyle(
                color: AppColors.onDark,
                fontSize: 16,
                fontWeight: FontWeight.w600,
                shadows: [
                  Shadow(color: AppColors.overlayScrim, blurRadius: 8),
                ],
              ),
            ),
          ],
          const SizedBox(height: 8),
          Text(
            timeLabel,
            style: const TextStyle(
              color: AppColors.onDarkMuted,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: 8,
      left: 8,
      right: 8,
      child: Row(
        children: [
          _GlassButton(
            icon: Icons.arrow_back,
            onTap: () => Navigator.of(context).pop(),
          ),
          Expanded(
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.onDark,
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: 40),
        ],
      ),
    );
  }
}

class _GlassButton extends StatelessWidget {
  const _GlassButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: AppColors.darkSurface,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.glassBorder),
        ),
        child: Icon(icon, color: AppColors.onDark, size: 20),
      ),
    );
  }
}

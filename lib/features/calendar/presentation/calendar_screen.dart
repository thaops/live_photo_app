import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/error_view.dart';
import '../../feed/domain/feed_model.dart';
import '../domain/calendar_provider.dart';
import 'day_story_screen.dart';

class CalendarScreen extends ConsumerWidget {
  const CalendarScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(calendarNotifierProvider);
    final notifier = ref.read(calendarNotifierProvider.notifier);

    return Scaffold(
      backgroundColor: AppColors.darkBg,
      appBar: AppBar(
        backgroundColor: AppColors.darkBg,
        foregroundColor: AppColors.onDark,
        elevation: 0,
        title: const Text(
          'Moment',
          style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700),
        ),
        actions: [
          IconButton(icon: const Icon(Icons.settings_outlined), onPressed: () {}),
        ],
      ),
      body: state.loading
          ? const Center(child: CircularProgressIndicator())
          : state.error != null
              ? ErrorView(
                  message: state.error!,
                  onRetry: () => ref.invalidate(calendarNotifierProvider),
                )
              : _CalendarBody(state: state, notifier: notifier),
    );
  }
}

class _CalendarBody extends StatelessWidget {
  const _CalendarBody({required this.state, required this.notifier});
  final CalendarState state;
  final CalendarNotifier notifier;

  @override
  Widget build(BuildContext context) {
    final totalMoments = state.data.values.fold(0, (sum, list) => sum + list.length);
    final monthLabel = DateFormat('MMMM, yyyy', 'vi').format(DateTime(state.year, state.month));

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _capitalize(monthLabel),
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                        color: AppColors.onDark,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Lưu giữ $totalMoments khoảnh khắc đáng nhớ trong tháng này.',
                      style: const TextStyle(color: AppColors.onDarkMuted, fontSize: 14),
                    ),
                  ],
                ),
              ),
              _MonthNavButtons(notifier: notifier),
            ],
          ),
          const SizedBox(height: 24),
          _CalendarTable(state: state),
        ],
      ),
    );
  }

  String _capitalize(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
}

class _MonthNavButtons extends StatelessWidget {
  const _MonthNavButtons({required this.notifier});
  final CalendarNotifier notifier;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _NavBtn(icon: Icons.chevron_left_rounded, onTap: notifier.prevMonth),
        const SizedBox(width: 8),
        _NavBtn(icon: Icons.chevron_right_rounded, onTap: notifier.nextMonth),
      ],
    );
  }
}

class _NavBtn extends StatelessWidget {
  const _NavBtn({required this.icon, required this.onTap});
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
          color: AppColors.darkSurfaceHi,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Icon(icon, color: AppColors.onDark),
      ),
    );
  }
}

class _CalendarTable extends StatelessWidget {
  const _CalendarTable({required this.state});
  final CalendarState state;

  static const _weekdays = ['T2', 'T3', 'T4', 'T5', 'T6', 'T7', 'CN'];

  @override
  Widget build(BuildContext context) {
    final firstDay = DateTime(state.year, state.month, 1);
    final startOffset = (firstDay.weekday - 1) % 7; // Monday = 0
    final daysInMonth = DateTime(state.year, state.month + 1, 0).day;
    final today = DateTime.now();

    // Build flat list of cells: nulls for empty leading slots, then day numbers
    final cells = <int?>[];
    for (var i = 0; i < startOffset; i++) {
      cells.add(null);
    }
    for (var d = 1; d <= daysInMonth; d++) {
      cells.add(d);
    }
    // Pad to complete last row
    while (cells.length % 7 != 0) {
      cells.add(null);
    }

    // Split into weeks
    final weeks = <List<int?>>[];
    for (var i = 0; i < cells.length; i += 7) {
      weeks.add(cells.sublist(i, i + 7));
    }

    return Table(
      children: [
        // Header row
        TableRow(
          children: _weekdays.map((d) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(
              d,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: AppColors.onDarkMuted,
                letterSpacing: 1.2,
              ),
            ),
          )).toList(),
        ),
        // Day rows
        ...weeks.map((week) => TableRow(
          children: week.map((day) {
            if (day == null) {
              return const SizedBox(height: 52);
            }
            final date = DateTime(state.year, state.month, day);
            final dateKey = DateFormat('yyyy-MM-dd').format(date);
            final photos = state.data[dateKey] ?? [];
            final isToday = date.year == today.year &&
                date.month == today.month &&
                date.day == today.day;

            return Padding(
              padding: const EdgeInsets.all(3),
              child: photos.isEmpty
                  ? _EmptyDayCell(day: day, isToday: isToday)
                  : _PhotoDayCell(
                      day: day,
                      photos: photos,
                      isToday: isToday,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) =>
                              DayStoryScreen(photos: photos, day: date),
                        ),
                      ),
                    ),
            );
          }).toList(),
        )),
      ],
    );
  }
}

class _EmptyDayCell extends StatelessWidget {
  const _EmptyDayCell({required this.day, required this.isToday});
  final int day;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    if (isToday) {
      return Container(
        height: 46,
        decoration: BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '$day',
              style: const TextStyle(
                color: AppColors.onDark,
                fontWeight: FontWeight.w700,
                fontSize: 14,
              ),
            ),
            const Text(
              'Hôm nay',
              style: TextStyle(color: AppColors.onDarkMuted, fontSize: 8, letterSpacing: 0.3),
            ),
          ],
        ),
      );
    }
    return Container(
      height: 46,
      decoration: BoxDecoration(
        color: AppColors.darkSurfaceHi,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Center(
        child: Text(
          '$day',
          style: const TextStyle(fontSize: 13, color: AppColors.onDarkMuted),
        ),
      ),
    );
  }
}

class _PhotoDayCell extends StatelessWidget {
  const _PhotoDayCell({
    required this.day,
    required this.photos,
    required this.isToday,
    required this.onTap,
  });
  final int day;
  final List<LivingPhoto> photos;
  final bool isToday;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 46,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          color: AppColors.darkSurfaceHi,
          border: isToday ? Border.all(color: AppColors.primary, width: 2) : null,
        ),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            // Fanned thumbnail stack
            Positioned.fill(
              child: Padding(
                padding: const EdgeInsets.all(5),
                child: _FannedThumbs(photos: photos),
              ),
            ),
            // Day number badge (top-left)
            Positioned(
              top: 3,
              left: 3,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                decoration: BoxDecoration(
                  color: AppColors.overlayScrim,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  '$day',
                  style: const TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    color: AppColors.onDark,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Fan-stack of up to the 3 most recent thumbnails for a day cell.
class _FannedThumbs extends StatelessWidget {
  const _FannedThumbs({required this.photos});
  final List<LivingPhoto> photos;

  @override
  Widget build(BuildContext context) {
    final sorted = ([...photos]
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt)))
        .take(3)
        .toList();
    final count = sorted.length;

    return LayoutBuilder(
      builder: (context, constraints) {
        final cardSize = constraints.biggest.shortestSide * 0.75;

        Widget card(LivingPhoto p) => SizedBox(
              width: cardSize,
              height: cardSize,
              child: _ThumbCard(photo: p),
            );

        if (count == 1) {
          return Center(child: card(sorted.first));
        }

        return Stack(
          alignment: Alignment.center,
          clipBehavior: Clip.none,
          children: [
            if (count >= 3)
              Transform.translate(
                offset: const Offset(-4, 2),
                child: Transform.rotate(angle: -0.16, child: card(sorted[2])),
              ),
            Transform.translate(
              offset: const Offset(4, 2),
              child: Transform.rotate(angle: 0.16, child: card(sorted[1])),
            ),
            // Newest on top, straight
            card(sorted.first),
          ],
        );
      },
    );
  }
}

class _ThumbCard extends StatelessWidget {
  const _ThumbCard({required this.photo});
  final LivingPhoto photo;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(6),
        color: AppColors.darkSurfaceHi,
        border: Border.all(color: AppColors.glassBorder),
        boxShadow: const [
          BoxShadow(color: AppColors.overlayScrim, blurRadius: 4),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(6),
        child: _buildThumbnail(photo),
      ),
    );
  }

  Widget _buildThumbnail(LivingPhoto photo) {
    final url = photo.thumbnailUrl ?? photo.frames.firstOrNull ?? '';
    if (url.isEmpty) {
      return const ColoredBox(color: AppColors.darkSurfaceHi);
    }
    return CachedNetworkImage(
      imageUrl: url,
      fit: BoxFit.cover,
      placeholder: (context, url) => const ColoredBox(color: AppColors.darkSurfaceHi),
      errorWidget: (context, url, error) => const ColoredBox(color: AppColors.darkSurfaceHi),
    );
  }
}

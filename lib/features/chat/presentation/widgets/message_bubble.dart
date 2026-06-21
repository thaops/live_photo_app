import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/living_frame_player.dart';
import '../../domain/chat_model.dart';

class MessageBubble extends StatelessWidget {
  const MessageBubble({super.key, required this.message, required this.isMe});
  final ChatMessage message;
  final bool isMe;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 4),
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
        child: Column(
          crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            _BubbleContent(message: message, isMe: isMe),
            const SizedBox(height: 2),
            Text(
              DateFormat('HH:mm').format(message.createdAt.toLocal()),
              style: const TextStyle(fontSize: 11, color: AppColors.onSurfaceMuted),
            ),
          ],
        ),
      ),
    );
  }
}

class _BubbleContent extends StatelessWidget {
  const _BubbleContent({required this.message, required this.isMe});
  final ChatMessage message;
  final bool isMe;

  @override
  Widget build(BuildContext context) {
    final bgColor = isMe ? AppColors.primary : AppColors.surfaceVariant;
    final textColor = isMe ? Colors.white : AppColors.onSurface;
    final radius = BorderRadius.only(
      topLeft: const Radius.circular(16),
      topRight: const Radius.circular(16),
      bottomLeft: isMe ? const Radius.circular(16) : const Radius.circular(4),
      bottomRight: isMe ? const Radius.circular(4) : const Radius.circular(16),
    );

    if (message.type == 'living_photo' && message.livingPhoto != null) {
      return Container(
        decoration: BoxDecoration(color: bgColor, borderRadius: radius),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.only(topLeft: radius.topLeft, topRight: radius.topRight),
              child: AspectRatio(
                aspectRatio: 4 / 5,
                child: LivingFramePlayer(
                  photoId: message.livingPhoto!.id,
                  frames: message.livingPhoto!.frames,
                  durationMs: message.livingPhoto!.durationMs,
                  audioUrl: message.livingPhoto!.audioUrl,
                  autoPlay: false,
                  aspectRatio: 4 / 5,
                ),
              ),
            ),
            if (message.content.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
                child: Text(message.content, style: TextStyle(color: textColor, fontSize: 15)),
              ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(color: bgColor, borderRadius: radius),
      child: Text(message.content, style: TextStyle(color: textColor, fontSize: 15, height: 1.4)),
    );
  }
}

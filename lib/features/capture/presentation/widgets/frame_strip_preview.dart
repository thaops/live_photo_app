import 'dart:io';
import 'package:flutter/material.dart';

class FrameStripPreview extends StatelessWidget {
  const FrameStripPreview({
    super.key,
    required this.frames,
    this.onAddMore,
  });
  final List<String> frames;
  final VoidCallback? onAddMore;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text('${frames.length} frame', style: const TextStyle(fontWeight: FontWeight.w600)),
            const Spacer(),
            TextButton.icon(
              onPressed: onAddMore,
              icon: const Icon(Icons.add, size: 16),
              label: const Text('Thêm'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 80,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: frames.length,
            separatorBuilder: (_, _) => const SizedBox(width: 6),
            itemBuilder: (_, i) => ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.file(
                File(frames[i]),
                width: 60,
                height: 80,
                fit: BoxFit.cover,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

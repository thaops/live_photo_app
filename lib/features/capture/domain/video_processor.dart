import 'dart:io';
import 'package:ffmpeg_kit_flutter_new/ffmpeg_kit.dart';
import 'package:ffmpeg_kit_flutter_new/return_code.dart';
import 'package:path_provider/path_provider.dart';

class VideoProcessResult {
  const VideoProcessResult({ required this.clip, required this.cover });
  final File clip;
  final File cover;
}

class VideoProcessor {
  static const double clipDuration = 2.4;

  /// Trim [source] từ [startMs] trong 2.4s, extract cover frame.
  static Future<VideoProcessResult> process(File source, int startMs) async {
    final dir = await getTemporaryDirectory();
    final ts = DateTime.now().millisecondsSinceEpoch;
    final clipPath = '${dir.path}/clip_$ts.mp4';
    final coverPath = '${dir.path}/cover_$ts.jpg';

    final startSec = startMs / 1000.0;

    // Trim clip
    final trimCmd =
        '-y -ss $startSec -i "${source.path}" -t $clipDuration -c:v libx264 -c:a aac -preset ultrafast "$clipPath"';
    final trimSession = await FFmpegKit.execute(trimCmd);
    if (!ReturnCode.isSuccess(await trimSession.getReturnCode())) {
      throw Exception('FFmpeg trim failed');
    }

    // Extract cover frame at startSec
    final coverCmd =
        '-y -ss $startSec -i "${source.path}" -frames:v 1 -q:v 2 "$coverPath"';
    final coverSession = await FFmpegKit.execute(coverCmd);
    if (!ReturnCode.isSuccess(await coverSession.getReturnCode())) {
      throw Exception('FFmpeg cover failed');
    }

    return VideoProcessResult(clip: File(clipPath), cover: File(coverPath));
  }
}

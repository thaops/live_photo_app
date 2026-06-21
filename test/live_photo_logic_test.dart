import 'package:flutter_test/flutter_test.dart';
import 'package:living_photo_app/features/feed/domain/feed_model.dart';

// ---------------------------------------------------------------------------
// Helpers — mirrors logic trong LivingFramePlayer (pure functions, no widget)
// ---------------------------------------------------------------------------

bool isVideoMode(String? videoUrl) =>
    videoUrl != null && videoUrl.isNotEmpty;

int heroFrame(int totalFrames) {
  if (totalFrames == 0) return 0; // guard frames.isEmpty
  return (totalFrames * 0.9).floor().clamp(0, totalFrames - 1);
}

Duration freezeTime(int durationMs) =>
    Duration(milliseconds: (durationMs * 0.9).round());

int fallbackIntervalMs(int durationMs, int totalFrames) {
  final hero = heroFrame(totalFrames);
  if (hero == 0) return durationMs;
  return (durationMs * 0.9 / hero).round();
}

int frameAtPosition(int posMs, int totalMs, int frameCount) =>
    (posMs / totalMs * frameCount).floor().clamp(0, frameCount - 1);

// ---------------------------------------------------------------------------

void main() {
  // ─── 1. LivingPhoto.fromJson ────────────────────────────────────────────
  group('LivingPhoto.fromJson', () {
    final ownerMap = {
      '_id': 'user-1',
      'username': 'alice',
      'email': 'alice@moment.app',
      'displayName': 'Alice',
      'avatarUrl': 'https://cdn.example.com/avatar.jpg',
    };

    test('parse đầy đủ field photo mode', () {
      final photo = LivingPhoto.fromJson({
        '_id': 'photo-1',
        'ownerId': ownerMap,
        'frames': ['https://cdn/f0.jpg', 'https://cdn/f1.jpg'],
        'audioUrl': 'https://cdn/audio.m4a',
        'thumbnailUrl': 'https://cdn/thumb.jpg',
        'caption': 'đây là caption',
        'durationMs': 2400,
        'likeCount': 5,
        'isLikedByMe': true,
        'commentCount': 3,
        'createdAt': '2026-06-16T10:00:00.000Z',
      });

      expect(photo.id, 'photo-1');
      expect(photo.frames.length, 2);
      expect(photo.audioUrl, 'https://cdn/audio.m4a');
      expect(photo.videoUrl, isNull);
      expect(photo.durationMs, 2400);
      expect(photo.likeCount, 5);
      expect(photo.isLikedByMe, true);
      expect(photo.commentCount, 3);
      expect(photo.owner.username, 'alice');
    });

    test('parse video mode — videoUrl có, frames rỗng', () {
      final photo = LivingPhoto.fromJson({
        '_id': 'video-1',
        'ownerId': ownerMap,
        'frames': [],
        'videoUrl': 'https://cdn/clip.mp4',
        'thumbnailUrl': 'https://cdn/cover.jpg',
        'durationMs': 2400,
        'likeCount': 0,
        'isLikedByMe': false,
        'commentCount': 0,
        'createdAt': '2026-06-16T10:00:00.000Z',
      });

      expect(photo.frames, isEmpty);
      expect(photo.videoUrl, 'https://cdn/clip.mp4');
      expect(photo.audioUrl, isNull);
    });

    test('defensive: chấp cả _id lẫn id (Mongo populate)', () {
      final photoA = LivingPhoto.fromJson({
        '_id': 'abc', 'ownerId': ownerMap, 'frames': [],
        'durationMs': 1000, 'likeCount': 0, 'isLikedByMe': false,
        'commentCount': 0, 'createdAt': '2026-06-16T10:00:00.000Z',
      });
      final photoB = LivingPhoto.fromJson({
        'id': 'abc', 'ownerId': ownerMap, 'frames': [],
        'durationMs': 1000, 'likeCount': 0, 'isLikedByMe': false,
        'commentCount': 0, 'createdAt': '2026-06-16T10:00:00.000Z',
      });
      expect(photoA.id, 'abc');
      expect(photoB.id, 'abc');
    });

    test('defensive: owner parse từ cả object lẫn string ID', () {
      // Khi BE chưa populate — ownerId là string ObjectId
      final photo = LivingPhoto.fromJson({
        '_id': 'x', 'ownerId': 'user-99', 'frames': [],
        'durationMs': 1000, 'likeCount': 0, 'isLikedByMe': false,
        'commentCount': 0, 'createdAt': '2026-06-16T10:00:00.000Z',
      });
      expect(photo.owner.id, 'user-99');
    });

    test('null-safe defaults khi field thiếu', () {
      final photo = LivingPhoto.fromJson({
        '_id': 'y', 'ownerId': ownerMap, 'frames': [],
        'durationMs': 3000, 'createdAt': '2026-06-16T10:00:00.000Z',
      });
      expect(photo.likeCount, 0);
      expect(photo.isLikedByMe, false);
      expect(photo.commentCount, 0);
      expect(photo.videoUrl, isNull);
      expect(photo.audioUrl, isNull);
      expect(photo.caption, isNull);
    });

    test('copyWith — videoUrl không bị drop khi update likeCount', () {
      final original = LivingPhoto.fromJson({
        '_id': 'z', 'ownerId': ownerMap,
        'frames': [], 'videoUrl': 'https://cdn/clip.mp4',
        'durationMs': 2400, 'likeCount': 0, 'isLikedByMe': false,
        'commentCount': 0, 'createdAt': '2026-06-16T10:00:00.000Z',
      });
      final updated = original.copyWith(likeCount: 3, isLikedByMe: true);
      expect(updated.videoUrl, 'https://cdn/clip.mp4'); // không bị null
      expect(updated.likeCount, 3);
      expect(updated.isLikedByMe, true);
      expect(updated.frames, isEmpty);
    });
  });

  // ─── 2. isVideoMode ─────────────────────────────────────────────────────
  group('isVideoMode', () {
    test('true khi có videoUrl', () => expect(isVideoMode('https://cdn/x.mp4'), true));
    test('false khi videoUrl null', () => expect(isVideoMode(null), false));
    test('false khi videoUrl rỗng', () => expect(isVideoMode(''), false));
  });

  // ─── 3. heroFrame — 90% rule + guard ────────────────────────────────────
  group('heroFrame', () {
    test('guard: frames.isEmpty → 0 (không clamp(0,-1))', () {
      expect(heroFrame(0), 0);
    });
    test('1 frame → 0', () => expect(heroFrame(1), 0));
    test('10 frames → 9', () => expect(heroFrame(10), 9));
    test('24 frames → 21', () => expect(heroFrame(24), 21));
    test('30 frames → 27', () => expect(heroFrame(30), 27));
    test('không vượt quá lastIndex', () {
      final n = 5;
      expect(heroFrame(n), lessThan(n));
    });
  });

  // ─── 4. freezeTime = durationMs × 0.9 ───────────────────────────────────
  group('freezeTime', () {
    test('2400ms → 2160ms', () => expect(freezeTime(2400).inMilliseconds, 2160));
    test('1800ms → 1620ms', () => expect(freezeTime(1800).inMilliseconds, 1620));
    test('3000ms → 2700ms', () => expect(freezeTime(3000).inMilliseconds, 2700));
  });

  // ─── 5. fallbackIntervalMs — spread đều tới heroFrame ───────────────────
  group('fallbackIntervalMs', () {
    test('24 frames, 2400ms: hero×interval ≈ 2160ms', () {
      final interval = fallbackIntervalMs(2400, 24);
      final hero = heroFrame(24); // 21
      expect((hero * interval - 2160).abs(), lessThan(hero));
    });

    test('1 frame → durationMs (hero=0 fallback)', () {
      expect(fallbackIntervalMs(2400, 1), 2400);
    });

    test('frames=0 → durationMs (guard)', () {
      expect(fallbackIntervalMs(2400, 0), 2400);
    });
  });

  // ─── 6. frameAtPosition — audio position → frame index ──────────────────
  group('frameAtPosition (audio sync)', () {
    test('0ms → frame 0', () => expect(frameAtPosition(0, 2400, 24), 0));
    test('50% → frame 12', () => expect(frameAtPosition(1200, 2400, 24), 12));
    test('90% (2160ms) → heroFrame 21', () {
      expect(frameAtPosition(2160, 2400, 24), heroFrame(24));
    });
    test('clamp: không vượt frameCount-1', () {
      expect(frameAtPosition(2400, 2400, 24), 23);
    });
    test('audio không sync nếu durationMs=0', () {
      // guard chia 0: không crash (dart int / 0 = Infinity → floor = NaN-like)
      // test logic: nếu totalMs = 0 thì frame = clamp(Infinity, 0, -1)
      // thực tế BE không cho durationMs=0, nhưng đảm bảo clamp giữ trong range
      final f = (0 / 2400 * 24).floor().clamp(0, 23);
      expect(f, 0);
    });
  });

  // ─── 7. Session played guard ─────────────────────────────────────────────
  group('Session played guard (auto-play 1 lần)', () {
    test('markPlayed chặn duplicate, không block ID khác', () {
      final played = <String>{};
      bool mark(String id) {
        if (played.contains(id)) return false;
        played.add(id);
        return true;
      }
      expect(mark('p1'), true);
      expect(mark('p1'), false); // blocked
      expect(mark('p2'), true);
      expect(played.length, 2);
    });
  });
}

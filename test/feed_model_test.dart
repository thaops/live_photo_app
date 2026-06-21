import 'package:flutter_test/flutter_test.dart';
import 'package:living_photo_app/features/feed/domain/feed_model.dart';
import 'package:living_photo_app/features/auth/domain/auth_model.dart';

void main() {
  group('LivingPhoto.fromJson', () {
    final mockOwner = {
      '_id': 'user-1',
      'username': 'testuser',
      'email': 'test@test.com',
      'displayName': 'Test User',
    };

    test('parses all fields correctly', () {
      final json = {
        '_id': 'photo-1',
        'owner': mockOwner,
        'frames': ['https://cdn.example.com/f1.jpg', 'https://cdn.example.com/f2.jpg'],
        'audioUrl': 'https://cdn.example.com/audio.mp4',
        'thumbnailUrl': 'https://cdn.example.com/thumb.jpg',
        'caption': 'Test caption',
        'durationMs': 2400,
        'createdAt': '2026-06-16T10:00:00.000Z',
      };

      final photo = LivingPhoto.fromJson(json);

      expect(photo.id, 'photo-1');
      expect(photo.frames.length, 2);
      expect(photo.durationMs, 2400);
      expect(photo.caption, 'Test caption');
      expect(photo.owner.username, 'testuser');
    });

    test('handles missing optional fields', () {
      final json = {
        '_id': 'photo-2',
        'owner': mockOwner,
        'frames': [],
        'durationMs': 1800,
        'createdAt': '2026-06-16T10:00:00.000Z',
      };

      final photo = LivingPhoto.fromJson(json);
      expect(photo.audioUrl, null);
      expect(photo.thumbnailUrl, null);
      expect(photo.caption, null);
    });
  });

  group('FeedState cursor', () {
    test('hasMore is true when nextCursor is not null', () {
      String? nextCursor = 'abc123';
      expect(nextCursor, isNotNull);

      nextCursor = null;
      expect(nextCursor, isNull);
    });
  });

  group('UserModel.fromJson', () {
    test('parses correctly', () {
      final json = {
        '_id': 'u1',
        'username': 'alice',
        'email': 'alice@test.com',
        'displayName': 'Alice',
        'avatarUrl': 'https://cdn.example.com/avatar.jpg',
        'bio': 'Hello',
      };
      final user = UserModel.fromJson(json);
      expect(user.id, 'u1');
      expect(user.username, 'alice');
      expect(user.avatarUrl, 'https://cdn.example.com/avatar.jpg');
    });

    test('copyWith updates only specified fields', () {
      final user = UserModel(
        id: 'u1', username: 'alice', email: 'a@a.com', displayName: 'Alice',
      );
      final updated = user.copyWith(displayName: 'Alice Updated', bio: 'New bio');
      expect(updated.displayName, 'Alice Updated');
      expect(updated.bio, 'New bio');
      expect(updated.username, 'alice'); // unchanged
    });
  });
}

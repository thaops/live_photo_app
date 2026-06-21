import 'package:flutter/foundation.dart';
import 'package:onesignal_flutter/onesignal_flutter.dart';

const _kOneSignalAppId = '60defdbb-19b7-43bb-9447-183d69b855d6';

class PushService {
  PushService._();

  static Future<void> init() async {
    if (kIsWeb) return;

    OneSignal.Debug.setLogLevel(OSLogLevel.warn);
    OneSignal.initialize(_kOneSignalAppId);

    // Request permission (Android 13+ / iOS)
    await OneSignal.Notifications.requestPermission(true);

    // Handle tap when app is killed/background
    OneSignal.Notifications.addClickListener(_onNotificationClick);
  }

  /// Call after successful login — links device token to our userId
  static Future<void> setUser(String userId) async {
    if (kIsWeb) return;
    await OneSignal.login(userId);
  }

  /// Call on logout — unlinks device
  static Future<void> clearUser() async {
    if (kIsWeb) return;
    await OneSignal.logout();
  }

  static void _onNotificationClick(OSNotificationClickEvent event) {
    final data = event.notification.additionalData;
    if (data == null) return;

    // Navigation is handled by the global navigatorKey in GoRouter
    // Data shape from API:
    //   new_post:       { type, livingPhotoId, thumbnailUrl }
    //   friend_request: { type, fromUserId }
    //   memory_invite:  { type, memoryId }
    //
    // GoRouter redirect will pick up the route on next build.
    // For now we store the pending route and handle it in app_router.dart
    _pendingRoute = _routeFromData(data);
  }

  static String? _pendingRoute;

  /// Consume once — called by GoRouter redirect on app resume
  static String? consumePendingRoute() {
    final r = _pendingRoute;
    _pendingRoute = null;
    return r;
  }

  static String? _routeFromData(Map<String, dynamic> data) {
    final type = data['type'] as String?;
    return switch (type) {
      'new_post' => '/feed',
      'friend_request' => '/friends',
      'memory_invite' => data['memoryId'] != null ? '/memories/${data['memoryId']}' : '/memories',
      _ => null,
    };
  }
}

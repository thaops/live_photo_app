abstract final class ApiConstants {
  static const baseUrl = String.fromEnvironment(
    'BASE_URL',
    defaultValue: 'http://192.168.1.4:3000/api',
  );

  static const register = '/auth/register';
  static const login = '/auth/login';

  static const usersMe = '/users/me';
  static const usersSearch = '/users/search';

  static const friends = '/friends';
  static const friendRequests = '/friends/requests';
  static const friendRequest = '/friends/request';

  static const livingPhotos = '/living-photos';
  static const uploadIntent = '/living-photos/upload-intent';

  static const memories = '/memories';
  static const memoriesMy = '/memories/my';

  static const feed = '/feed';
  static const calendar = '/calendar';

  static const notifications = '/notifications';
  static const notificationsUnreadCount = '/notifications/unread-count';
  static const notificationsReadAll = '/notifications/read-all';

  static const wsUrl = String.fromEnvironment(
    'WS_URL',
    defaultValue: 'http://192.168.86.217:3000',
  );
  static const wsNamespace = '/ws';
}

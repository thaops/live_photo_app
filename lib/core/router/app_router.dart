import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../features/auth/domain/auth_provider.dart';
import '../../features/auth/domain/auth_model.dart';
import '../../features/auth/presentation/auth_screen.dart';
import '../../features/capture/presentation/capture_screen.dart';
import '../../features/home/presentation/home_screen.dart';
import '../../features/friends/presentation/friends_screen.dart';
import '../../features/memories/presentation/memories_screen.dart';
import '../../features/memories/presentation/memory_detail_screen.dart';
import '../../features/notifications/presentation/notifications_screen.dart';
import '../../features/profile/presentation/edit_profile_screen.dart';
import '../../features/chat/presentation/chat_screen.dart';
import '../../features/chat/presentation/conversations_screen.dart';
import '../../features/users/presentation/user_profile_screen.dart';
import '../push/push_service.dart';

part 'app_router.g.dart';

@riverpod
GoRouter appRouter(Ref ref) {
  final authState = ref.watch(authNotifierProvider);

  return GoRouter(
    initialLocation: '/feed',
    redirect: (context, state) {
      final isLoggedIn = authState.token != null;
      final isAuthRoute = state.matchedLocation == '/auth';
      if (!isLoggedIn && !isAuthRoute) return '/auth';
      if (isLoggedIn && isAuthRoute) return '/feed';
      if (isLoggedIn) {
        final pending = PushService.consumePendingRoute();
        if (pending != null && pending != state.matchedLocation) return pending;
      }
      return null;
    },
    routes: [
      GoRoute(path: '/auth', builder: (_, _) => const AuthScreen()),

      // Shell tabs: Feed | Calendar
      ShellRoute(
        builder: (context, state, child) => HomeScreen(child: child),
        routes: [
          GoRoute(path: '/feed', builder: (_, _) => const SizedBox()),
          GoRoute(path: '/calendar', builder: (_, _) => const SizedBox()),
        ],
      ),

      // Full-screen routes (outside shell — no bottom nav)
      GoRoute(path: '/capture', builder: (_, _) => const CaptureScreen()),
      GoRoute(path: '/chat', builder: (_, _) => const ConversationsScreen()),
      GoRoute(path: '/friends', builder: (_, _) => const FriendsScreen()),
      GoRoute(path: '/memories', builder: (_, _) => const MemoriesScreen()),
      GoRoute(
        path: '/memories/:id',
        builder: (_, state) =>
            MemoryDetailScreen(id: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/notifications',
        builder: (_, _) => const NotificationsScreen(),
      ),
      GoRoute(
        path: '/chat/:userId',
        builder: (_, state) => ChatScreen(otherUser: state.extra as UserModel),
      ),
      GoRoute(
        path: '/profile/edit',
        builder: (_, _) => const EditProfileScreen(),
      ),
      GoRoute(
        path: '/users/:username',
        builder: (_, state) =>
            UserProfileScreen(username: state.pathParameters['username']!),
      ),
    ],
  );
}

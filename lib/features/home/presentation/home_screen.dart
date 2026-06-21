import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../calendar/presentation/calendar_screen.dart';
import '../../feed/presentation/feed_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.child});
  final Widget child;

  static int _indexFromLocation(String location) {
    if (location.startsWith('/calendar')) return 1;
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).matchedLocation;
    final index = _indexFromLocation(location);

    const pages = [
      FeedScreen(),
      CalendarScreen(),
    ];

    return pages[index];
  }
}

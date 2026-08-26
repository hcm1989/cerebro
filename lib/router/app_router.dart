import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../screens/daily_history_screen.dart';
import '../screens/diaper_form_screen.dart';
import '../screens/feeding_form_screen.dart';
import '../screens/home_screen.dart';
import '../screens/note_form_screen.dart';
import '../screens/notes_list_screen.dart';
import '../screens/sleep_form_screen.dart';
import '../screens/stats_screen.dart';
import '../screens/water_form_screen.dart';
import '../screens/weight_form_screen.dart';
import '../widgets/app_shell.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final rootKey = GlobalKey<NavigatorState>();
  return GoRouter(
    navigatorKey: rootKey,
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return AppShell(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/',
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/history',
                builder: (context, state) => const DailyHistoryScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/stats',
                builder: (context, state) => const StatsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/notes',
                builder: (context, state) => const NotesListScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        parentNavigatorKey: rootKey,
        path: '/feeding',
        builder: (context, state) => const FeedingFormScreen(),
      ),
      GoRoute(
        parentNavigatorKey: rootKey,
        path: '/sleep',
        builder: (context, state) => const SleepFormScreen(),
      ),
      GoRoute(
        parentNavigatorKey: rootKey,
        path: '/diaper',
        builder: (context, state) => const DiaperFormScreen(),
      ),
      GoRoute(
        parentNavigatorKey: rootKey,
        path: '/weight',
        builder: (context, state) => const WeightFormScreen(),
      ),
      GoRoute(
        parentNavigatorKey: rootKey,
        path: '/water',
        builder: (context, state) => const WaterFormScreen(),
      ),
      GoRoute(
        parentNavigatorKey: rootKey,
        path: '/notes/new',
        builder: (context, state) => const NoteFormScreen(),
      ),
    ],
  );
});

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../models/weight_entry.dart';

import '../screens/account_screen.dart';
import '../screens/appointment_form_screen.dart';
import '../screens/baby_list_screen.dart';
import '../screens/baby_profile_screen.dart';
import '../screens/care_list_screen.dart';
import '../screens/creche_screen.dart';
import '../screens/daily_history_screen.dart';
import '../screens/diaper_form_screen.dart';
import '../screens/family_screen.dart';
import '../screens/feeding_form_screen.dart';
import '../screens/growth_screen.dart';
import '../screens/health_list_screen.dart';
import '../screens/height_form_screen.dart';
import '../screens/home_screen.dart';
import '../screens/join_family_screen.dart';
import '../screens/medication_form_screen.dart';
import '../screens/milestone_form_screen.dart';
import '../screens/milestone_list_screen.dart';
import '../screens/mother_meal_form_screen.dart';
import '../screens/mother_screen.dart';
import '../screens/mother_sleep_form_screen.dart';
import '../screens/mother_walk_form_screen.dart';
import '../screens/mother_walk_track_screen.dart';
import '../screens/more_screen.dart';
import '../screens/mother_water_form_screen.dart';
import '../screens/note_form_screen.dart';
import '../screens/notes_list_screen.dart';
import '../screens/reminder_settings_screen.dart';
import '../screens/sign_in_screen.dart';
import '../screens/sign_up_screen.dart';
import '../screens/sleep_cue_form_screen.dart';
import '../screens/solid_food_form_screen.dart';
import '../screens/sleep_form_screen.dart';
import '../screens/stats_screen.dart';
import '../screens/stock_screen.dart';
import '../screens/symptom_form_screen.dart';
import '../screens/vaccine_form_screen.dart';
import '../screens/water_form_screen.dart';
import '../screens/weight_form_screen.dart';
import '../screens/weekly_report_screen.dart';
import '../screens/welcome_screen.dart';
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
                path: '/more',
                builder: (context, state) => const MoreScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        parentNavigatorKey: rootKey,
        path: '/feeding',
        builder: (context, state) => FeedingFormScreen(
          entryId: state.uri.queryParameters['id'],
          fromCreche: state.uri.queryParameters['origin'] == 'creche',
        ),
      ),
      GoRoute(
        parentNavigatorKey: rootKey,
        path: '/solid',
        builder: (context, state) => SolidFoodFormScreen(
          entryId: state.uri.queryParameters['id'],
          fromCreche: state.uri.queryParameters['origin'] == 'creche',
        ),
      ),
      GoRoute(
        parentNavigatorKey: rootKey,
        path: '/sleep',
        builder: (context, state) => SleepFormScreen(
          entryId: state.uri.queryParameters['id'],
          fromCreche: state.uri.queryParameters['origin'] == 'creche',
        ),
      ),
      GoRoute(
        parentNavigatorKey: rootKey,
        path: '/sleep-cue',
        builder: (context, state) => const SleepCueFormScreen(),
      ),
      GoRoute(
        parentNavigatorKey: rootKey,
        path: '/diaper',
        builder: (context, state) => DiaperFormScreen(
          entryId: state.uri.queryParameters['id'],
          fromCreche: state.uri.queryParameters['origin'] == 'creche',
        ),
      ),
      GoRoute(
        parentNavigatorKey: rootKey,
        path: '/weight',
        builder: (context, state) => WeightFormScreen(
          entryId: state.uri.queryParameters['id'],
          initialSubject: state.uri.queryParameters['subject'] == 'mother'
              ? WeightSubject.mother
              : null,
        ),
      ),
      GoRoute(
        parentNavigatorKey: rootKey,
        path: '/water',
        builder: (context, state) => WaterFormScreen(
          entryId: state.uri.queryParameters['id'],
        ),
      ),
      GoRoute(
        parentNavigatorKey: rootKey,
        path: '/notes',
        builder: (context, state) => const NotesListScreen(),
      ),
      GoRoute(
        parentNavigatorKey: rootKey,
        path: '/notes/new',
        builder: (context, state) => NoteFormScreen(
          entryId: state.uri.queryParameters['id'],
          fromCreche: state.uri.queryParameters['origin'] == 'creche',
        ),
      ),
      GoRoute(
        parentNavigatorKey: rootKey,
        path: '/health',
        builder: (context, state) => const HealthListScreen(),
      ),
      GoRoute(
        parentNavigatorKey: rootKey,
        path: '/creche',
        builder: (context, state) => const CrecheScreen(),
      ),
      GoRoute(
        parentNavigatorKey: rootKey,
        path: '/stock',
        builder: (context, state) => const StockScreen(),
      ),
      GoRoute(
        parentNavigatorKey: rootKey,
        path: '/symptom',
        builder: (context, state) => SymptomFormScreen(
          entryId: state.uri.queryParameters['id'],
          fromCreche: state.uri.queryParameters['origin'] == 'creche',
        ),
      ),
      GoRoute(
        parentNavigatorKey: rootKey,
        path: '/medication',
        builder: (context, state) => MedicationFormScreen(
          entryId: state.uri.queryParameters['id'],
          fromCreche: state.uri.queryParameters['origin'] == 'creche',
        ),
      ),
      GoRoute(
        parentNavigatorKey: rootKey,
        path: '/settings',
        builder: (context, state) => const ReminderSettingsScreen(),
      ),
      GoRoute(
        parentNavigatorKey: rootKey,
        path: '/welcome',
        builder: (context, state) => const WelcomeScreen(),
      ),
      GoRoute(
        parentNavigatorKey: rootKey,
        path: '/sign-in',
        builder: (context, state) => const SignInScreen(),
      ),
      GoRoute(
        parentNavigatorKey: rootKey,
        path: '/sign-up',
        builder: (context, state) => const SignUpScreen(),
      ),
      GoRoute(
        parentNavigatorKey: rootKey,
        path: '/account',
        builder: (context, state) => const AccountScreen(),
      ),
      GoRoute(
        parentNavigatorKey: rootKey,
        path: '/family',
        builder: (context, state) => const FamilyScreen(),
      ),
      GoRoute(
        parentNavigatorKey: rootKey,
        path: '/family-join',
        builder: (context, state) => const JoinFamilyScreen(),
      ),
      GoRoute(
        parentNavigatorKey: rootKey,
        path: '/weekly-report',
        builder: (context, state) {
          final raw = state.uri.queryParameters['monday'];
          DateTime? monday;
          if (raw != null && raw.isNotEmpty) {
            monday = DateTime.tryParse(raw);
          }
          return WeeklyReportScreen(initialMonday: monday);
        },
      ),
      GoRoute(
        parentNavigatorKey: rootKey,
        path: '/baby',
        builder: (context, state) => const BabyListScreen(),
      ),
      GoRoute(
        parentNavigatorKey: rootKey,
        path: '/baby/edit',
        builder: (context, state) => BabyProfileScreen(
          babyId: state.uri.queryParameters['id'],
          isNew: state.uri.queryParameters['new'] == '1',
        ),
      ),
      GoRoute(
        parentNavigatorKey: rootKey,
        path: '/growth',
        builder: (context, state) => const GrowthScreen(),
      ),
      GoRoute(
        parentNavigatorKey: rootKey,
        path: '/milestones',
        builder: (context, state) => const MilestoneListScreen(),
      ),
      GoRoute(
        parentNavigatorKey: rootKey,
        path: '/milestone',
        builder: (context, state) => MilestoneFormScreen(
          entryId: state.uri.queryParameters['id'],
        ),
      ),
      GoRoute(
        parentNavigatorKey: rootKey,
        path: '/care',
        builder: (context, state) => const CareListScreen(),
      ),
      GoRoute(
        parentNavigatorKey: rootKey,
        path: '/vaccine',
        builder: (context, state) => VaccineFormScreen(
          entryId: state.uri.queryParameters['id'],
        ),
      ),
      GoRoute(
        parentNavigatorKey: rootKey,
        path: '/appointment',
        builder: (context, state) => AppointmentFormScreen(
          entryId: state.uri.queryParameters['id'],
        ),
      ),
      GoRoute(
        parentNavigatorKey: rootKey,
        path: '/mother',
        builder: (context, state) => const MotherScreen(),
      ),
      GoRoute(
        parentNavigatorKey: rootKey,
        path: '/mother-meal',
        builder: (context, state) => MotherMealFormScreen(
          entryId: state.uri.queryParameters['id'],
        ),
      ),
      GoRoute(
        parentNavigatorKey: rootKey,
        path: '/mother-water',
        builder: (context, state) => MotherWaterFormScreen(
          entryId: state.uri.queryParameters['id'],
        ),
      ),
      GoRoute(
        parentNavigatorKey: rootKey,
        path: '/mother-walk',
        builder: (context, state) => MotherWalkFormScreen(
          entryId: state.uri.queryParameters['id'],
        ),
      ),
      GoRoute(
        parentNavigatorKey: rootKey,
        path: '/mother-walk-track',
        builder: (context, state) => const MotherWalkTrackScreen(),
      ),
      GoRoute(
        parentNavigatorKey: rootKey,
        path: '/mother-sleep',
        builder: (context, state) => MotherSleepFormScreen(
          entryId: state.uri.queryParameters['id'],
        ),
      ),
      GoRoute(
        parentNavigatorKey: rootKey,
        path: '/height',
        builder: (context, state) => HeightFormScreen(
          entryId: state.uri.queryParameters['id'],
        ),
      ),
    ],
  );
});

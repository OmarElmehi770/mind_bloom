import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/ai_assistant/domain/entities/ai_chat_entities.dart';
import '../../features/ai_assistant/domain/services/emergency_keyword_detector.dart';
import '../../features/ai_assistant/presentation/pages/ai_assistant_screen.dart';
import '../../features/ai_assistant/presentation/pages/emergency_screen.dart';
import '../../features/auth/presentation/pages/forgot_password_screen.dart';
import '../../features/auth/presentation/pages/login_screen.dart';
import '../../features/auth/presentation/pages/register_screen.dart';
import '../../features/calendar/presentation/pages/calendar_screen.dart';
import '../../features/children/presentation/pages/add_child_screen.dart';
import '../../features/children/presentation/pages/child_profile_screen.dart';
import '../../features/children/presentation/pages/milestones_screen.dart';
import '../../features/children/presentation/pages/observations_diary_screen.dart';
import '../../features/home/presentation/pages/home_screen.dart';
import '../../features/onboarding/presentation/pages/splash_screen.dart';
import '../../features/onboarding/presentation/pages/welcome_screen.dart';
import '../../features/profile/presentation/pages/profile_screen.dart';
import '../shell/main_shell.dart';
import 'routes.dart';

final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');

GoRouter createRouter() {
  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: AppRoutes.splash,
    routes: [
      // Top-level onboarding & auth routes
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.welcome,
        builder: (context, state) => const WelcomeScreen(),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.register,
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: AppRoutes.forgotPassword,
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: AppRoutes.addChildOnboarding,
        builder: (context, state) => const AddChildScreen(isFirstChild: true),
      ),
      GoRoute(
        path: AppRoutes.emergency,
        builder: (context, state) {
          final extra = state.extra;
          if (extra is AiEmergencyInfo) {
            return EmergencyScreen(
              initialScenario: extra.scenario,
              emergencyInfo: extra,
            );
          }
          if (extra is EmergencyScenario) {
            return EmergencyScreen(initialScenario: extra);
          }
          return const EmergencyScreen();
        },
      ),

      // Child Hub routes
      GoRoute(
        path: AppRoutes.childProfile,
        builder: (context, state) => ChildProfileScreen(
          childId: state.pathParameters['id']!,
        ),
      ),
      GoRoute(
        path: AppRoutes.childMilestones,
        builder: (context, state) => MilestonesScreen(
          childId: state.pathParameters['id']!,
        ),
      ),
      GoRoute(
        path: AppRoutes.childObservations,
        builder: (context, state) => ObservationsDiaryScreen(
          childId: state.pathParameters['id']!,
        ),
      ),
      GoRoute(
        path: AppRoutes.childrenNew,
        builder: (context, state) => const AddChildScreen(isFirstChild: false),
      ),

      // Profile
      GoRoute(
        path: AppRoutes.profile,
        builder: (context, state) => const ProfileScreen(),
      ),

      // 4-Tab Stateful Bottom Navigation Shell
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) => MainShell(navigationShell: navigationShell),
        branches: [
          // Branch 0: Home
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.home,
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          // Branch 1: Milestones
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.milestones,
                builder: (context, state) => const MilestonesScreen(),
              ),
            ],
          ),
          // Branch 2: Calendar
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.calendar,
                builder: (context, state) => const CalendarScreen(),
              ),
            ],
          ),
          // Branch 3: Bloom AI
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.aiAssistant,
                builder: (context, state) => const AiAssistantScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
}

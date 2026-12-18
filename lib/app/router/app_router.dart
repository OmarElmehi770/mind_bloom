import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/activities/presentation/pages/activities_screen.dart';
import '../../features/activities/presentation/pages/article_detail_screen.dart';
import '../../features/activities/presentation/pages/color_reaction_game.dart';
import '../../features/activities/presentation/pages/developmental_questionnaire_screen.dart';
import '../../features/activities/presentation/pages/memory_match_game.dart';
import '../../features/activities/presentation/pages/shape_sorter_game.dart';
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
import '../../features/children/presentation/pages/progress_timeline_screen.dart';
import '../../features/community/presentation/pages/community_screen.dart';
import '../../features/home/presentation/pages/home_screen.dart';
import '../../features/onboarding/presentation/pages/splash_screen.dart';
import '../../features/onboarding/presentation/pages/welcome_screen.dart';
import '../../features/specialists/presentation/pages/booking_confirmed_screen.dart';
import '../../features/specialists/presentation/pages/booking_consent_screen.dart';
import '../../features/specialists/presentation/pages/booking_payment_screen.dart';
import '../../features/specialists/presentation/pages/booking_slots_screen.dart';
import '../../features/specialists/presentation/pages/my_bookings_screen.dart';
import '../../features/specialists/presentation/pages/specialist_profile_screen.dart';
import '../../features/specialists/presentation/pages/specialists_screen.dart';
import '../../features/consent/presentation/pages/consent_manager_screen.dart';
import '../../features/telehealth/presentation/pages/telehealth_screen.dart';
import '../../features/marketplace/presentation/pages/cart_screen.dart';
import '../../features/marketplace/presentation/pages/checkout_screen.dart';
import '../../features/marketplace/presentation/pages/marketplace_screen.dart';
import '../../features/marketplace/presentation/pages/order_detail_screen.dart';
import '../../features/marketplace/presentation/pages/orders_screen.dart';
import '../../features/marketplace/presentation/pages/product_detail_screen.dart';
import '../../features/community/presentation/pages/create_post_screen.dart';
import '../../features/community/presentation/pages/post_detail_screen.dart';
import '../../features/notifications/presentation/pages/notifications_screen.dart';
import '../../features/profile/presentation/pages/profile_screen.dart';
import '../../features/treatment_plans/presentation/pages/treatment_plan_detail_screen.dart';
import '../../features/treatment_plans/presentation/pages/treatment_plan_invoice_screen.dart';
import '../../features/treatment_plans/presentation/pages/treatment_plans_screen.dart';
import '../shell/dev_components_screen.dart';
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
        path: AppRoutes.devComponents,
        builder: (context, state) => const DevComponentsScreen(),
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
        path: AppRoutes.childProgress,
        builder: (context, state) => ProgressTimelineScreen(
          childId: state.pathParameters['id']!,
        ),
      ),

      // Activities Hub routes
      GoRoute(
        path: AppRoutes.articleDetail,
        builder: (context, state) => ArticleDetailScreen(
          articleId: state.pathParameters['id']!,
        ),
      ),
      GoRoute(
        path: AppRoutes.game,
        builder: (context, state) {
          final gameId = state.pathParameters['gameId'];
          if (gameId == 'shape-sorter') return const ShapeSorterGame();
          if (gameId == 'color-reaction') return const ColorReactionGame();
          return const MemoryMatchGame();
        },
      ),
      GoRoute(
        path: AppRoutes.questionnaire,
        builder: (context, state) => const DevelopmentalQuestionnaireScreen(),
      ),

      // Specialists Directory & Booking Flow
      GoRoute(
        path: AppRoutes.specialists,
        builder: (context, state) => const SpecialistsScreen(),
      ),
      GoRoute(
        path: AppRoutes.specialistProfile,
        builder: (context, state) => SpecialistProfileScreen(
          specialistId: state.pathParameters['id']!,
        ),
      ),
      GoRoute(
        path: AppRoutes.bookingSlots,
        builder: (context, state) => BookingSlotsScreen(
          specialistId: state.pathParameters['id']!,
        ),
      ),
      GoRoute(
        path: AppRoutes.bookingConsent,
        builder: (context, state) => BookingConsentScreen(
          specialistId: state.pathParameters['id']!,
        ),
      ),
      GoRoute(
        path: AppRoutes.bookingPayment,
        builder: (context, state) => BookingPaymentScreen(
          specialistId: state.pathParameters['id']!,
        ),
      ),
      GoRoute(
        path: AppRoutes.bookingConfirmed,
        builder: (context, state) => BookingConfirmedScreen(
          specialistId: state.pathParameters['id']!,
        ),
      ),
      GoRoute(
        path: AppRoutes.myBookings,
        builder: (context, state) => const MyBookingsScreen(),
      ),

      // Treatment Plans & Invoices
      GoRoute(
        path: AppRoutes.treatmentPlans,
        builder: (context, state) => const TreatmentPlansScreen(),
      ),
      GoRoute(
        path: AppRoutes.treatmentPlanDetail,
        builder: (context, state) => TreatmentPlanDetailScreen(
          planId: state.pathParameters['id']!,
        ),
      ),
      GoRoute(
        path: AppRoutes.treatmentPlanInvoice,
        builder: (context, state) => TreatmentPlanInvoiceScreen(
          planId: state.pathParameters['id']!,
        ),
      ),

      // Privacy & Consent Manager (FR-06, FR-07)
      GoRoute(
        path: AppRoutes.consentManager,
        builder: (context, state) => const ConsentManagerScreen(),
      ),

      // Telehealth Consultation (FR-09)
      GoRoute(
        path: AppRoutes.telehealth,
        builder: (context, state) => TelehealthScreen(
          bookingId: state.pathParameters['bookingId']!,
        ),
      ),

      // Milestone 5: Marketplace & Orders
      GoRoute(
        path: AppRoutes.marketplace,
        builder: (context, state) => const MarketplaceScreen(),
      ),
      GoRoute(
        path: AppRoutes.productDetail,
        builder: (context, state) => ProductDetailScreen(
          productId: state.pathParameters['id']!,
        ),
      ),
      GoRoute(
        path: AppRoutes.cart,
        builder: (context, state) => const CartScreen(),
      ),
      GoRoute(
        path: AppRoutes.checkout,
        builder: (context, state) => const CheckoutScreen(),
      ),
      GoRoute(
        path: AppRoutes.orders,
        builder: (context, state) => const OrdersScreen(),
      ),
      GoRoute(
        path: AppRoutes.orderDetail,
        builder: (context, state) => OrderDetailScreen(
          orderId: state.pathParameters['id']!,
        ),
      ),

      // Milestone 5: Community Hub
      GoRoute(
        path: AppRoutes.communityPost,
        builder: (context, state) => PostDetailScreen(
          postId: state.pathParameters['id']!,
        ),
      ),
      GoRoute(
        path: AppRoutes.communityNew,
        builder: (context, state) => const CreatePostScreen(),
      ),

      // Milestone 5: Notifications & Profile
      GoRoute(
        path: AppRoutes.notifications,
        builder: (context, state) => const NotificationsScreen(),
      ),
      GoRoute(
        path: AppRoutes.profile,
        builder: (context, state) => const ProfileScreen(),
      ),
      GoRoute(
        path: AppRoutes.childrenNew,
        builder: (context, state) => const AddChildScreen(isFirstChild: false),
      ),
      GoRoute(
        path: AppRoutes.specialistConsents,
        builder: (context, state) => const ConsentManagerScreen(),
      ),

      // 5-Tab Stateful Bottom Navigation Shell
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
          // Branch 1: Calendar
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.calendar,
                builder: (context, state) => const CalendarScreen(),
              ),
            ],
          ),
          // Branch 2: Bloom AI (Center highlighted)
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.aiAssistant,
                builder: (context, state) => const AiAssistantScreen(),
              ),
            ],
          ),
          // Branch 3: Activities
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.activities,
                builder: (context, state) => const ActivitiesScreen(),
              ),
            ],
          ),
          // Branch 4: Community
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.community,
                builder: (context, state) => const CommunityScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
}

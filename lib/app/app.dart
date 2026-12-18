import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../core/theme/app_theme.dart';
import '../features/activities/presentation/cubit/activities_cubit.dart';
import '../features/auth/presentation/cubit/auth_cubit.dart';
import '../features/children/presentation/cubit/children_cubit.dart';
import '../features/calendar/presentation/cubit/calendar_cubit.dart';
import '../features/ai_assistant/presentation/cubit/ai_assistant_cubit.dart';
import '../features/specialists/presentation/cubit/booking_flow_cubit.dart';
import '../features/specialists/presentation/cubit/my_bookings_cubit.dart';
import '../features/specialists/presentation/cubit/specialists_cubit.dart';
import '../features/consent/presentation/cubit/consent_cubit.dart';
import '../features/notifications/presentation/cubit/notifications_cubit.dart';
import '../features/marketplace/presentation/cubit/cart_cubit.dart';
import '../features/marketplace/presentation/cubit/marketplace_cubit.dart';
import '../features/marketplace/presentation/cubit/orders_cubit.dart';
import '../features/community/presentation/cubit/community_cubit.dart';
import '../features/treatment_plans/presentation/cubit/treatment_plans_cubit.dart';
import 'di/injection.dart';
import 'router/app_router.dart';

class MindBloomApp extends StatefulWidget {
  const MindBloomApp({super.key});

  @override
  State<MindBloomApp> createState() => _MindBloomAppState();
}

class _MindBloomAppState extends State<MindBloomApp> {
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _router = createRouter();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthCubit>.value(value: sl<AuthCubit>()),
        BlocProvider<ChildrenCubit>.value(value: sl<ChildrenCubit>()),
        BlocProvider<ActivitiesCubit>.value(value: sl<ActivitiesCubit>()),
        BlocProvider<CalendarCubit>.value(value: sl<CalendarCubit>()..loadEvents()),
        BlocProvider<AiAssistantCubit>.value(value: sl<AiAssistantCubit>()),
        BlocProvider<BookingFlowCubit>.value(value: sl<BookingFlowCubit>()),
        BlocProvider<ConsentCubit>.value(value: sl<ConsentCubit>()),
        BlocProvider<SpecialistsCubit>.value(value: sl<SpecialistsCubit>()),
        BlocProvider<MyBookingsCubit>.value(value: sl<MyBookingsCubit>()),
        BlocProvider<TreatmentPlansCubit>.value(value: sl<TreatmentPlansCubit>()),
        BlocProvider<NotificationsCubit>.value(value: sl<NotificationsCubit>()..loadNotifications()),
        BlocProvider<MarketplaceCubit>.value(value: sl<MarketplaceCubit>()),
        BlocProvider<CartCubit>.value(value: sl<CartCubit>()),
        BlocProvider<OrdersCubit>.value(value: sl<OrdersCubit>()..loadOrders()),
        BlocProvider<CommunityCubit>.value(value: sl<CommunityCubit>()..loadPosts()),
      ],
      child: MaterialApp.router(
        title: 'MindBloom',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        routerConfig: _router,
      ),
    );
  }
}

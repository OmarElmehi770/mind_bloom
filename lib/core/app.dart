import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../features/ai_assistant/presentation/cubit/ai_assistant_cubit.dart';
import '../features/auth/presentation/cubit/auth_cubit.dart';
import '../features/calendar/presentation/cubit/calendar_cubit.dart';
import '../features/children/presentation/cubit/children_cubit.dart';
import 'di/injection.dart';
import 'router/app_router.dart';
import 'theme/app_theme.dart';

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
        BlocProvider<CalendarCubit>.value(
          value: sl<CalendarCubit>()..loadEvents(),
        ),
        BlocProvider<AiAssistantCubit>.value(value: sl<AiAssistantCubit>()),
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

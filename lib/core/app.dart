import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../features/ai_assistant/presentation/bloc/ai_assistant_bloc.dart';
import '../features/auth/presentation/bloc/auth_bloc.dart';
import '../features/calendar/presentation/bloc/calendar_bloc.dart';
import '../features/calendar/presentation/bloc/calendar_bloc_event.dart';
import '../features/children/presentation/bloc/children_bloc.dart';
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
        BlocProvider<AuthBloc>.value(value: sl<AuthBloc>()),
        BlocProvider<ChildrenBloc>.value(value: sl<ChildrenBloc>()),
        BlocProvider<CalendarBloc>.value(
          value: sl<CalendarBloc>()..add(const CalendarEventsLoaded()),
        ),
        BlocProvider<AiAssistantBloc>.value(value: sl<AiAssistantBloc>()),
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

import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/config/app_config.dart';
import '../../core/mock/fixtures_loader.dart';
import '../../core/mock/mock_database.dart';
import '../../core/mock/mock_latency.dart';
import '../../core/network/ai_dio_client.dart';
import '../../core/network/auth_interceptor.dart';
import '../../core/network/dio_client.dart';
import '../../features/ai_assistant/data/datasources/ai_assistant_remote_data_source.dart';
import '../../features/ai_assistant/data/datasources/dio_ai_assistant_remote_data_source.dart';
import '../../features/ai_assistant/data/datasources/mock_ai_triage_engine.dart';
import '../../features/ai_assistant/data/repositories/ai_assistant_repository_impl.dart';
import '../../features/ai_assistant/domain/repositories/ai_assistant_repository.dart';
import '../../features/ai_assistant/domain/services/emergency_keyword_detector.dart';
import '../../features/ai_assistant/domain/usecases/ai_assistant_usecases.dart';
import '../../features/ai_assistant/presentation/cubit/ai_assistant_cubit.dart';
import '../../features/auth/data/datasources/auth_local_data_source.dart';
import '../../features/auth/data/datasources/auth_remote_data_source.dart';
import '../../features/auth/data/datasources/dio_auth_remote_data_source.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/domain/usecases/auth_usecases.dart';
import '../../features/auth/presentation/cubit/auth_cubit.dart';
import '../../features/auth/presentation/cubit/auth_form_cubits.dart';
import '../../features/calendar/data/datasources/calendar_remote_data_source.dart';
import '../../features/calendar/data/repositories/calendar_repository_impl.dart';
import '../../features/calendar/domain/repositories/calendar_repository.dart';
import '../../features/calendar/domain/usecases/calendar_usecases.dart';
import '../../features/calendar/presentation/cubit/calendar_cubit.dart';
import '../../features/children/data/datasources/children_remote_data_source.dart';
import '../../features/children/data/datasources/dio_children_remote_data_source.dart';
import '../../features/children/data/datasources/dio_milestones_remote_data_source.dart';
import '../../features/children/data/datasources/dio_observations_remote_data_source.dart';
import '../../features/children/data/datasources/milestones_remote_data_source.dart';
import '../../features/children/data/datasources/observations_remote_data_source.dart';
import '../../features/children/data/repositories/children_repository_impl.dart';
import '../../features/children/data/repositories/milestones_repository_impl.dart';
import '../../features/children/data/repositories/observations_repository_impl.dart';
import '../../features/children/domain/repositories/children_repository.dart';
import '../../features/children/domain/repositories/milestones_repository.dart';
import '../../features/children/domain/repositories/observations_repository.dart';
import '../../features/children/domain/usecases/children_usecases.dart';
import '../../features/children/presentation/cubit/add_child_cubit.dart';
import '../../features/children/presentation/cubit/children_cubit.dart';
import '../../features/children/presentation/cubit/milestones_cubit.dart';
import '../../features/children/presentation/cubit/observations_cubit.dart';

final sl = GetIt.instance;
final getIt = sl;

/// Configures dependency injection.
///
/// Designed with abstract repository contracts so Mock data sources can be
/// swapped with Dio REST implementations in a single line here.
Future<void> configureDependencies() async {
  // External
  final prefs = await SharedPreferences.getInstance();
  sl.registerSingleton<SharedPreferences>(prefs);

  // Mock Database & Latency (mock-only)
  sl.registerLazySingleton<FixturesLoader>(() => const FixturesLoader());
  final mockDb = MockDatabase(loader: sl<FixturesLoader>());
  await mockDb.init();
  sl.registerSingleton<MockDatabase>(mockDb);
  sl.registerLazySingleton<MockLatency>(() => MockLatency());

  // Auth - Local Data Source & Networking
  sl.registerLazySingleton<AuthLocalDataSource>(
    () => SharedPrefsAuthLocalDataSource(sl<SharedPreferences>()),
  );
  sl.registerLazySingleton<AuthInterceptor>(
    () => AuthInterceptor(sl<AuthLocalDataSource>()),
  );
  sl.registerLazySingleton<DioClient>(
    () => DioClient(authInterceptor: sl<AuthInterceptor>()),
  );
  sl.registerLazySingleton<AuthRemoteDataSource>(
    () => AppConfig.useRealBackend
        ? DioAuthRemoteDataSource(sl<DioClient>())
        : MockAuthRemoteDataSource(sl<MockDatabase>(), sl<MockLatency>()),
  );

  // Auth - Repository
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(remote: sl<AuthRemoteDataSource>(), local: sl<AuthLocalDataSource>()),
  );

  // Auth - Use Cases
  sl.registerLazySingleton(() => GetCurrentUser(sl<AuthRepository>()));
  sl.registerLazySingleton(() => LoginUser(sl<AuthRepository>()));
  sl.registerLazySingleton(() => RegisterUser(sl<AuthRepository>()));
  sl.registerLazySingleton(() => SendPasswordReset(sl<AuthRepository>()));
  sl.registerLazySingleton(() => LogoutUser(sl<AuthRepository>()));

  // Auth - Cubits
  sl.registerSingleton<AuthCubit>(AuthCubit(sl<GetCurrentUser>(), sl<LogoutUser>()));
  sl.registerFactory(() => LoginCubit(sl<LoginUser>()));
  sl.registerFactory(() => RegisterCubit(sl<RegisterUser>()));
  sl.registerFactory(() => ForgotPasswordCubit(sl<SendPasswordReset>()));

  // Children - Data Sources & Repository
  sl.registerLazySingleton<ChildrenRemoteDataSource>(
    () => AppConfig.useRealBackend
        ? DioChildrenRemoteDataSource(sl<DioClient>())
        : MockChildrenRemoteDataSource(sl<MockDatabase>(), sl<MockLatency>()),
  );
  sl.registerLazySingleton<ChildrenRepository>(
    () => ChildrenRepositoryImpl(sl<ChildrenRemoteDataSource>()),
  );

  // Children - Use Cases
  sl.registerLazySingleton(() => GetChildren(sl<ChildrenRepository>()));
  sl.registerLazySingleton(() => AddChild(sl<ChildrenRepository>()));
  sl.registerLazySingleton(() => UpdateChild(sl<ChildrenRepository>()));
  sl.registerLazySingleton(() => DeleteChild(sl<ChildrenRepository>()));

  // Children - Cubits
  sl.registerSingleton<ChildrenCubit>(
    ChildrenCubit(
      sl<GetChildren>(),
      updateChildUseCase: sl<UpdateChild>(),
      deleteChildUseCase: sl<DeleteChild>(),
    ),
  );
  sl.registerFactory(() => AddChildCubit(sl<AddChild>()));

  // Milestones
  sl.registerLazySingleton<MilestonesRemoteDataSource>(
    () => AppConfig.useRealBackend
        ? DioMilestonesRemoteDataSource(sl<DioClient>())
        : MockMilestonesRemoteDataSource(sl<MockDatabase>(), sl<MockLatency>()),
  );
  sl.registerLazySingleton<MilestonesRepository>(
    () => MilestonesRepositoryImpl(sl<MilestonesRemoteDataSource>()),
  );
  sl.registerFactory(() => MilestonesCubit(sl<MilestonesRepository>()));

  // Observations
  sl.registerLazySingleton<ObservationsRemoteDataSource>(
    () => AppConfig.useRealBackend
        ? DioObservationsRemoteDataSource(sl<DioClient>())
        : MockObservationsRemoteDataSource(sl<MockDatabase>(), sl<MockLatency>()),
  );
  sl.registerLazySingleton<ObservationsRepository>(
    () => ObservationsRepositoryImpl(sl<ObservationsRemoteDataSource>()),
  );
  sl.registerFactory(() => ObservationsCubit(sl<ObservationsRepository>()));

  // Calendar
  sl.registerLazySingleton<CalendarRemoteDataSource>(
    () => CalendarRemoteDataSourceImpl(sl<MockDatabase>(), sl<MockLatency>()),
  );
  sl.registerLazySingleton<CalendarRepository>(
    () => CalendarRepositoryImpl(sl<CalendarRemoteDataSource>()),
  );
  sl.registerLazySingleton(() => GetCalendarEventsUseCase(sl<CalendarRepository>()));
  sl.registerLazySingleton(() => AddReminderUseCase(sl<CalendarRepository>()));
  sl.registerLazySingleton(() => DeleteReminderUseCase(sl<CalendarRepository>()));
  sl.registerLazySingleton(() => SnoozeAiTaskUseCase(sl<CalendarRepository>()));
  sl.registerLazySingleton(() => CompleteCalendarEventUseCase(sl<CalendarRepository>()));
  sl.registerLazySingleton(() => ApproveRescheduleUseCase(sl<CalendarRepository>()));
  sl.registerLazySingleton(() => DeclineRescheduleUseCase(sl<CalendarRepository>()));
  sl.registerLazySingleton(
    () => CalendarCubit(
      getCalendarEvents: sl<GetCalendarEventsUseCase>(),
      addReminder: sl<AddReminderUseCase>(),
      deleteReminder: sl<DeleteReminderUseCase>(),
      snoozeAiTaskUseCase: sl<SnoozeAiTaskUseCase>(),
      completeEvent: sl<CompleteCalendarEventUseCase>(),
      approveRescheduleUseCase: sl<ApproveRescheduleUseCase>(),
      declineRescheduleUseCase: sl<DeclineRescheduleUseCase>(),
    ),
  );

  // AI Assistant
  sl.registerLazySingleton(() => AiDioClient(baseUrl: AppConfig.aiBaseUrl));
  sl.registerLazySingleton(() => const EmergencyKeywordDetector());
  sl.registerLazySingleton(
    () => MockAiTriageEngine(sl<MockDatabase>(), sl<MockLatency>()),
  );
  sl.registerLazySingleton<AiAssistantRemoteDataSource>(
    () => AppConfig.useRealBackend
        ? DioAiAssistantRemoteDataSource(sl<AiDioClient>())
        : sl<MockAiTriageEngine>(),
  );
  sl.registerLazySingleton<AiAssistantRepository>(
    () => AiAssistantRepositoryImpl(
      sl<AiAssistantRemoteDataSource>(),
      sl<MockDatabase>(),
      prefs: sl<SharedPreferences>(),
      milestonesRepository: sl<MilestonesRepository>(),
      observationsRepository: sl<ObservationsRepository>(),
    ),
  );
  sl.registerLazySingleton(
    () => ProcessChatMessageUseCase(
      sl<AiAssistantRepository>(),
      detector: sl<EmergencyKeywordDetector>(),
    ),
  );
  sl.registerLazySingleton(
    () => ScheduleMonitoringPlanUseCase(sl<AiAssistantRepository>()),
  );
  sl.registerLazySingleton(
    () => ClearChatHistoryUseCase(sl<AiAssistantRepository>()),
  );
  sl.registerLazySingleton(
    () => AiAssistantCubit(
      processChatMessage: sl<ProcessChatMessageUseCase>(),
      clearChatHistory: sl<ClearChatHistoryUseCase>(),
      detector: sl<EmergencyKeywordDetector>(),
    ),
  );
}

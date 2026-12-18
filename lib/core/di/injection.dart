import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/ai_assistant/data/datasources/ai_assistant_remote_data_source.dart';
import '../../features/ai_assistant/data/datasources/dio_ai_assistant_remote_data_source.dart';
import '../../features/ai_assistant/data/datasources/mock_ai_triage_engine.dart';
import '../../features/ai_assistant/data/repositories/ai_assistant_repository_impl.dart';
import '../../features/ai_assistant/domain/repositories/ai_assistant_repository.dart';
import '../../features/ai_assistant/domain/services/emergency_keyword_detector.dart';
import '../../features/ai_assistant/presentation/bloc/ai_assistant_bloc.dart';
import '../../features/auth/data/datasources/auth_local_data_source.dart';
import '../../features/auth/data/datasources/auth_remote_data_source.dart';
import '../../features/auth/data/datasources/dio_auth_remote_data_source.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../features/auth/presentation/bloc/auth_form_bloc.dart';
import '../../features/calendar/data/datasources/calendar_remote_data_source.dart';
import '../../features/calendar/data/repositories/calendar_repository_impl.dart';
import '../../features/calendar/domain/repositories/calendar_repository.dart';
import '../../features/calendar/presentation/bloc/calendar_bloc.dart';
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
import '../../features/children/presentation/bloc/add_child_bloc.dart';
import '../../features/children/presentation/bloc/children_bloc.dart';
import '../../features/children/presentation/bloc/milestones_bloc.dart';
import '../../features/children/presentation/bloc/observations_bloc.dart';
import '../config/app_config.dart';
import '../mock/fixtures_loader.dart';
import '../mock/mock_database.dart';
import '../mock/mock_latency.dart';
import '../network/ai_dio_client.dart';
import '../network/auth_interceptor.dart';
import '../network/dio_client.dart';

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

  // Auth - Repository & BLoCs
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(
      remote: sl<AuthRemoteDataSource>(),
      local: sl<AuthLocalDataSource>(),
    ),
  );
  sl.registerSingleton<AuthBloc>(AuthBloc(sl<AuthRepository>()));
  sl.registerFactory(() => AuthFormBloc(sl<AuthRepository>()));

  // Children - Data Sources, Repository & BLoCs
  sl.registerLazySingleton<ChildrenRemoteDataSource>(
    () => AppConfig.useRealBackend
        ? DioChildrenRemoteDataSource(sl<DioClient>())
        : MockChildrenRemoteDataSource(sl<MockDatabase>(), sl<MockLatency>()),
  );
  sl.registerLazySingleton<ChildrenRepository>(
    () => ChildrenRepositoryImpl(sl<ChildrenRemoteDataSource>()),
  );
  sl.registerSingleton<ChildrenBloc>(ChildrenBloc(sl<ChildrenRepository>()));
  sl.registerFactory(() => AddChildBloc(sl<ChildrenRepository>()));

  // Milestones
  sl.registerLazySingleton<MilestonesRemoteDataSource>(
    () => AppConfig.useRealBackend
        ? DioMilestonesRemoteDataSource(sl<DioClient>())
        : MockMilestonesRemoteDataSource(sl<MockDatabase>(), sl<MockLatency>()),
  );
  sl.registerLazySingleton<MilestonesRepository>(
    () => MilestonesRepositoryImpl(sl<MilestonesRemoteDataSource>()),
  );
  sl.registerFactory(() => MilestonesBloc(sl<MilestonesRepository>()));

  // Observations
  sl.registerLazySingleton<ObservationsRemoteDataSource>(
    () => AppConfig.useRealBackend
        ? DioObservationsRemoteDataSource(sl<DioClient>())
        : MockObservationsRemoteDataSource(sl<MockDatabase>(), sl<MockLatency>()),
  );
  sl.registerLazySingleton<ObservationsRepository>(
    () => ObservationsRepositoryImpl(sl<ObservationsRemoteDataSource>()),
  );
  sl.registerFactory(() => ObservationsBloc(sl<ObservationsRepository>()));

  // Calendar
  sl.registerLazySingleton<CalendarRemoteDataSource>(
    () => CalendarRemoteDataSourceImpl(sl<MockDatabase>(), sl<MockLatency>()),
  );
  sl.registerLazySingleton<CalendarRepository>(
    () => CalendarRepositoryImpl(sl<CalendarRemoteDataSource>()),
  );
  sl.registerLazySingleton(() => CalendarBloc(sl<CalendarRepository>()));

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
    () => AiAssistantBloc(
      repository: sl<AiAssistantRepository>(),
      detector: sl<EmergencyKeywordDetector>(),
    ),
  );
}

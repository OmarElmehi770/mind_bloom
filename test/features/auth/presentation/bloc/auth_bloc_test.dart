import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mommies_groub/core/utils/app_types.dart';
import 'package:mommies_groub/features/auth/domain/entities/app_user.dart';
import 'package:mommies_groub/features/auth/domain/repositories/auth_repository.dart';
import 'package:mommies_groub/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:mommies_groub/features/auth/presentation/bloc/auth_event.dart';
import 'package:mommies_groub/features/auth/presentation/bloc/auth_form_bloc.dart';
import 'package:mommies_groub/features/auth/presentation/bloc/auth_form_event.dart';
import 'package:mommies_groub/features/auth/presentation/bloc/auth_state.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late MockAuthRepository mockRepo;
  late AuthBloc authBloc;
  late AuthFormBloc authFormBloc;

  final testUser = AppUser(
    id: 'u_123',
    fullName: 'Sara Ahmed',
    email: 'sara@mindbloom.app',
    createdAt: DateTime(2026, 1, 1),
  );

  setUp(() {
    mockRepo = MockAuthRepository();
    authBloc = AuthBloc(mockRepo);
    authFormBloc = AuthFormBloc(mockRepo);
  });

  tearDown(() async {
    await authBloc.close();
    await authFormBloc.close();
  });

  group('AuthBloc', () {
    test('initial state is AuthState.unknown', () {
      expect(authBloc.state, const AuthState.unknown());
    });

    test('AuthRestoreSessionRequested emits authenticated when user exists', () async {
      when(() => mockRepo.currentUser()).thenAnswer((_) async => testUser);

      final done = authBloc.stream.firstWhere((s) => s.status != AuthStatus.unknown);
      authBloc.add(const AuthRestoreSessionRequested());
      await done;

      expect(authBloc.state, AuthState.authenticated(testUser));
      verify(() => mockRepo.currentUser()).called(1);
    });

    test('AuthRestoreSessionRequested emits unauthenticated when no session exists', () async {
      when(() => mockRepo.currentUser()).thenAnswer((_) async => null);

      final done = authBloc.stream.firstWhere((s) => s.status != AuthStatus.unknown);
      authBloc.add(const AuthRestoreSessionRequested());
      await done;

      expect(authBloc.state, const AuthState.unauthenticated());
    });

    test('AuthAuthenticated directly emits authenticated state', () async {
      final done = authBloc.stream.first;
      authBloc.add(AuthAuthenticated(testUser));
      await done;

      expect(authBloc.state, AuthState.authenticated(testUser));
    });

    test('AuthLogoutRequested calls logout and emits unauthenticated', () async {
      when(() => mockRepo.logout()).thenAnswer((_) async {});

      final done = authBloc.stream.first;
      authBloc.add(const AuthLogoutRequested());
      await done;

      expect(authBloc.state, const AuthState.unauthenticated());
      verify(() => mockRepo.logout()).called(1);
    });
  });

  group('AuthFormBloc', () {
    test('LoginSubmitted emits success with user on valid credentials', () async {
      when(() => mockRepo.login(email: 'sara@mindbloom.app', password: 'Password1!'))
          .thenAnswer((_) async => testUser);

      final states = <SubmitStatus>[];
      final sub = authFormBloc.stream.listen((s) => states.add(s.status));

      authFormBloc.add(const LoginSubmitted(
        email: 'sara@mindbloom.app',
        password: 'Password1!',
      ));

      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);
      await sub.cancel();

      expect(states, [SubmitStatus.submitting, SubmitStatus.success]);
      expect(authFormBloc.state.user, testUser);
    });

    test('LoginSubmitted emits failure with clean message on exception', () async {
      when(() => mockRepo.login(email: 'sara@mindbloom.app', password: 'wrong'))
          .thenThrow(Exception('Invalid credentials'));

      final done = authFormBloc.stream.firstWhere((s) => s.status == SubmitStatus.failure);
      authFormBloc.add(const LoginSubmitted(
        email: 'sara@mindbloom.app',
        password: 'wrong',
      ));
      await done;

      expect(authFormBloc.state.status, SubmitStatus.failure);
      expect(authFormBloc.state.errorMessage, 'Invalid credentials');
    });
  });
}

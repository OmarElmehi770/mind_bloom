import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mommies_groub/core/result/result.dart';
import 'package:mommies_groub/core/usecase/usecase.dart';
import 'package:mommies_groub/features/auth/domain/entities/app_user.dart';
import 'package:mommies_groub/features/auth/domain/usecases/auth_usecases.dart';
import 'package:mommies_groub/features/auth/presentation/cubit/auth_cubit.dart';

class MockGetCurrentUser extends Mock implements GetCurrentUser {}

class MockLogoutUser extends Mock implements LogoutUser {}

void main() {
  late MockGetCurrentUser mockGetCurrentUser;
  late MockLogoutUser mockLogoutUser;
  late AuthCubit authCubit;

  final testUser = AppUser(
    id: 'u_123',
    fullName: 'Sara Ahmed',
    email: 'sara@mindbloom.app',
    createdAt: DateTime(2026, 1, 1),
  );

  setUpAll(() {
    registerFallbackValue(const NoParams());
  });

  setUp(() {
    mockGetCurrentUser = MockGetCurrentUser();
    mockLogoutUser = MockLogoutUser();
    authCubit = AuthCubit(mockGetCurrentUser, mockLogoutUser);
  });

  tearDown(() {
    authCubit.close();
  });

  test('initial state is AuthState.unknown', () {
    expect(authCubit.state, const AuthState.unknown());
  });

  test('restoreSession emits authenticated when user exists', () async {
    when(() => mockGetCurrentUser(any())).thenAnswer((_) async => Ok(testUser));

    await authCubit.restoreSession();

    expect(authCubit.state, AuthState.authenticated(testUser));
    verify(() => mockGetCurrentUser(const NoParams())).called(1);
  });

  test('restoreSession emits unauthenticated when no session exists', () async {
    when(() => mockGetCurrentUser(any())).thenAnswer((_) async => const Ok(null));

    await authCubit.restoreSession();

    expect(authCubit.state, const AuthState.unauthenticated());
  });

  test('authenticated method directly emits authenticated state', () {
    authCubit.authenticated(testUser);
    expect(authCubit.state, AuthState.authenticated(testUser));
  });

  test('logout calls logout use case and emits unauthenticated', () async {
    when(() => mockLogoutUser(any())).thenAnswer((_) async => const Ok(null));

    await authCubit.logout();

    expect(authCubit.state, const AuthState.unauthenticated());
    verify(() => mockLogoutUser(const NoParams())).called(1);
  });
}

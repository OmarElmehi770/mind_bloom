import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mommies_groub/core/di/injection.dart';
import 'package:mommies_groub/core/theme/app_theme.dart';
import 'package:mommies_groub/core/utils/age_calculator.dart';
import 'package:mommies_groub/core/utils/app_types.dart';
import 'package:mommies_groub/core/widgets/ai_disclaimer_banner.dart';
import 'package:mommies_groub/core/widgets/mb_avatar.dart';
import 'package:mommies_groub/core/widgets/mb_badges.dart';
import 'package:mommies_groub/core/widgets/mb_button.dart';
import 'package:mommies_groub/core/widgets/mb_logo.dart';
import 'package:mommies_groub/features/auth/domain/entities/app_user.dart';
import 'package:mommies_groub/features/auth/domain/repositories/auth_repository.dart';
import 'package:mommies_groub/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:mommies_groub/features/auth/presentation/bloc/auth_event.dart';
import 'package:mommies_groub/features/calendar/domain/repositories/calendar_repository.dart';
import 'package:mommies_groub/features/calendar/presentation/bloc/calendar_bloc.dart';
import 'package:mommies_groub/features/children/domain/entities/child.dart';
import 'package:mommies_groub/features/children/domain/entities/milestone.dart';
import 'package:mommies_groub/features/children/domain/entities/observation.dart';
import 'package:mommies_groub/features/children/domain/repositories/children_repository.dart';
import 'package:mommies_groub/features/children/domain/repositories/milestones_repository.dart';
import 'package:mommies_groub/features/children/domain/repositories/observations_repository.dart';
import 'package:mommies_groub/features/children/presentation/bloc/children_bloc.dart';
import 'package:mommies_groub/features/children/presentation/bloc/children_event.dart';
import 'package:mommies_groub/features/children/presentation/bloc/milestones_bloc.dart';
import 'package:mommies_groub/features/children/presentation/bloc/observations_bloc.dart';
import 'package:mommies_groub/features/home/presentation/pages/home_screen.dart';
import 'package:mommies_groub/features/onboarding/presentation/pages/welcome_screen.dart';
import 'package:mommies_groub/features/profile/presentation/pages/profile_screen.dart';

class _MockAuthRepo extends Mock implements AuthRepository {}

class _MockChildrenRepo extends Mock implements ChildrenRepository {}

class _MockMilestonesRepo extends Mock implements MilestonesRepository {}

class _MockObservationsRepo extends Mock implements ObservationsRepository {}

class _MockCalendarRepo extends Mock implements CalendarRepository {}

void main() {
  group('Design System & UI Components', () {
    testWidgets('MbButton renders label and triggers callback on tap', (tester) async {
      var pressed = false;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: MbButton(
              label: 'Test Button',
              onPressed: () => pressed = true,
            ),
          ),
        ),
      );

      expect(find.text('Test Button'), findsOneWidget);
      await tester.tap(find.text('Test Button'));
      await tester.pumpAndSettle();

      expect(pressed, isTrue);
    });

    testWidgets('Semantic badges render correct labels', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: const Scaffold(
            body: Column(
              children: [
                TriageBadge(TriageLevel.green),
                TriageBadge(TriageLevel.orange),
                TriageBadge(TriageLevel.red),
                VerifiedBadge(),
                AdminApprovedBadge(),
              ],
            ),
          ),
        ),
      );

      expect(find.text('Guidance'), findsOneWidget);
      expect(find.text('Monitor'), findsOneWidget);
      expect(find.text('See a specialist'), findsOneWidget);
      expect(find.text('Verified Specialist'), findsOneWidget);
      expect(find.text('Admin Approved'), findsOneWidget);
    });

    testWidgets('AI Disclaimer Banner renders statutory notice', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: const Scaffold(
            body: AiDisclaimerBanner(),
          ),
        ),
      );

      expect(find.textContaining('preliminary guidance'), findsOneWidget);
      expect(find.textContaining('not a medical diagnosis'), findsOneWidget);
    });

    testWidgets('MbAvatar renders initial on pastel background', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: const Scaffold(
            body: MbAvatar(initial: 'A', colorIndex: 0),
          ),
        ),
      );

      expect(find.text('A'), findsOneWidget);
    });

    testWidgets('MbLogo renders brand mark and wordmark', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: const Scaffold(
            body: MbLogo(showWordmark: true),
          ),
        ),
      );

      expect(find.byType(MbLogo), findsOneWidget);
    });

    testWidgets('WelcomeScreen renders slides and navigation actions', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: const WelcomeScreen(),
        ),
      );

      expect(find.text('MindBloom'), findsOneWidget);
      expect(find.text('Get Started'), findsOneWidget);
      expect(find.text('I already have an account'), findsOneWidget);
    });

    testWidgets('ProfileScreen renders My Children header with Switch and Add Child without overflow on 360px width',
        (tester) async {
      final authBloc = AuthBloc(_MockAuthRepo())
        ..add(AuthAuthenticated(AppUser(
          id: 'u1',
          fullName: 'Nora Bennett',
          email: 'nora@example.test',
          createdAt: DateTime(2026, 1, 1),
        )));
      final childrenBloc = ChildrenBloc(_MockChildrenRepo())
        ..add(ChildAdded(Child(
          id: 'c1',
          parentId: 'u1',
          name: 'Liam',
          dateOfBirth: DateTime(2021, 1, 1),
          sex: BiologicalSex.male,
          avatarColorIndex: 0,
          createdAt: DateTime(2026, 1, 1),
        )))
        ..add(ChildAdded(Child(
          id: 'c2',
          parentId: 'u1',
          name: 'Zain',
          dateOfBirth: DateTime(2023, 1, 1),
          sex: BiologicalSex.male,
          avatarColorIndex: 1,
          createdAt: DateTime(2026, 1, 2),
        )));

      await tester.binding.setSurfaceSize(const Size(360, 780));
      addTearDown(() async {
        await tester.binding.setSurfaceSize(null);
        await authBloc.close();
        await childrenBloc.close();
      });

      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider.value(value: authBloc),
            BlocProvider.value(value: childrenBloc),
          ],
          child: MaterialApp(
            theme: AppTheme.light,
            home: const ProfileScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('My Children'), findsOneWidget);
      expect(find.text('Switch'), findsOneWidget);
      expect(find.text('Add Child'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('HomeScreen falls back to all milestones when exact age-band subset is empty and shows Recent Observations + Ask Bloom AI',
        (tester) async {
      await sl.reset();
      final milestonesRepo = _MockMilestonesRepo();
      final observationsRepo = _MockObservationsRepo();
      final calendarRepo = _MockCalendarRepo();

      when(() => milestonesRepo.getMilestonesForChild('c1')).thenAnswer((_) async => const [
            Milestone(
              id: 'm1',
              ageBand: AgeBand.toddler,
              domain: MilestoneDomain.speech,
              title: 'First words',
              description: 'Says words',
              isCompleted: true,
            ),
            Milestone(
              id: 'm2',
              ageBand: AgeBand.preschool,
              domain: MilestoneDomain.physical,
              title: 'Hops on one foot',
              description: 'Balances briefly',
              isCompleted: false,
            ),
          ]);
      when(() => observationsRepo.getObservationsForChild('c1')).thenAnswer((_) async => [
            Observation(
              id: 'o1',
              childId: 'c1',
              category: 'Language',
              note: 'Shared a story after school.',
              createdAt: DateTime(2026, 12, 18),
            ),
          ]);
      when(() => calendarRepo.getEvents()).thenAnswer((_) async => const []);

      sl.registerFactory(() => MilestonesBloc(milestonesRepo));
      sl.registerFactory(() => ObservationsBloc(observationsRepo));

      final authBloc = AuthBloc(_MockAuthRepo())
        ..add(AuthAuthenticated(AppUser(
          id: 'u1',
          fullName: 'Nora Bennett',
          email: 'nora@example.test',
          createdAt: DateTime(2026, 1, 1),
        )));
      final childrenBloc = ChildrenBloc(_MockChildrenRepo())
        ..add(ChildAdded(Child(
          id: 'c1',
          parentId: 'u1',
          name: 'Omar',
          // 6 years old -> AgeBand.earlySchool (which has 0 matching items above)
          dateOfBirth: DateTime.now().subtract(const Duration(days: 365 * 6)),
          sex: BiologicalSex.male,
          avatarColorIndex: 0,
          createdAt: DateTime(2026, 1, 1),
        )));
      final calendarBloc = CalendarBloc(calendarRepo);

      addTearDown(() async {
        await authBloc.close();
        await childrenBloc.close();
        await calendarBloc.close();
        await sl.reset();
      });

      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider.value(value: authBloc),
            BlocProvider.value(value: childrenBloc),
            BlocProvider.value(value: calendarBloc),
          ],
          child: MaterialApp(
            theme: AppTheme.light,
            home: const HomeScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('1 of 2 developmental goals achieved'), findsOneWidget);
      expect(find.text('Recent Observations'), findsOneWidget);
      expect(find.text('Shared a story after school.'), findsOneWidget);
      expect(find.text('Ask Bloom AI'), findsOneWidget);
    });
  });
}

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mommies_groub/features/activities/presentation/cubit/activities_cubit.dart';
import 'package:mommies_groub/features/activities/presentation/pages/memory_match_game.dart';
import 'package:mommies_groub/features/children/domain/entities/child.dart';
import 'package:mommies_groub/features/children/presentation/cubit/children_cubit.dart';

class MockChildrenCubit extends Mock implements ChildrenCubit {}
class MockActivitiesCubit extends Mock implements ActivitiesCubit {}

void main() {
  late MockChildrenCubit mockChildrenCubit;
  late MockActivitiesCubit mockActivitiesCubit;

  final testChild = Child(
    id: 'c_1',
    parentId: 'u_1',
    name: 'Adam',
    dateOfBirth: DateTime(2023, 6, 1),
    sex: BiologicalSex.male,
    avatarColorIndex: 0,
    createdAt: DateTime(2026, 1, 1),
  );

  setUp(() {
    mockChildrenCubit = MockChildrenCubit();
    mockActivitiesCubit = MockActivitiesCubit();

    when(() => mockChildrenCubit.state).thenReturn(
      ChildrenState(
        status: ChildrenStatus.loaded,
        children: [testChild],
        activeChildId: testChild.id,
      ),
    );
  });

  testWidgets('MemoryMatchGame renders grid of 12 cards and stats bar', (tester) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      MaterialApp(
        home: MultiBlocProvider(
          providers: [
            BlocProvider<ChildrenCubit>.value(value: mockChildrenCubit),
            BlocProvider<ActivitiesCubit>.value(value: mockActivitiesCubit),
          ],
          child: const MemoryMatchGame(),
        ),
      ),
    );

    expect(find.text('Memory Match'), findsOneWidget);
    expect(find.text('0 moves'), findsOneWidget);
    expect(find.text('0/6 matched'), findsOneWidget);

    // Initial 12 cards show card back icon
    expect(find.byIcon(Icons.star_border_rounded), findsNWidgets(12));

    // Tap first card to flip it
    await tester.tap(find.byIcon(Icons.star_border_rounded).first);
    await tester.pump();

    // Now only 11 cards are unflipped
    expect(find.byIcon(Icons.star_border_rounded), findsNWidgets(11));
  });
}

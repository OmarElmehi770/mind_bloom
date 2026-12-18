import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mommies_groub/core/presentation/submit_status.dart';
import 'package:mommies_groub/core/result/result.dart';
import 'package:mommies_groub/features/children/domain/entities/child.dart';
import 'package:mommies_groub/features/children/domain/repositories/children_repository.dart';
import 'package:mommies_groub/features/children/domain/usecases/children_usecases.dart';
import 'package:mommies_groub/features/children/presentation/cubit/add_child_cubit.dart';

class MockAddChild extends Mock implements AddChild {}

void main() {
  late MockAddChild mockAddChild;
  late AddChildCubit addChildCubit;

  final testChild = Child(
    id: 'c_1',
    parentId: 'u_1',
    name: 'Adam',
    dateOfBirth: DateTime(2024, 3, 8),
    sex: BiologicalSex.male,
    avatarColorIndex: 0,
    createdAt: DateTime(2026, 1, 1),
  );

  setUpAll(() {
    registerFallbackValue(const NewChild(
      parentId: 'u_1',
      name: 'Adam',
      dateOfBirth: null,
      sex: null,
    ));
  });

  setUp(() {
    mockAddChild = MockAddChild();
    addChildCubit = AddChildCubit(mockAddChild);
  });

  tearDown(() {
    addChildCubit.close();
  });

  test('initial state has idle status and null fields', () {
    expect(addChildCubit.state.status, SubmitStatus.idle);
    expect(addChildCubit.state.dateOfBirth, isNull);
    expect(addChildCubit.state.sex, isNull);
  });

  test('dobChanged updates dateOfBirth in state', () {
    final dob = DateTime(2024, 3, 8);
    addChildCubit.dobChanged(dob);
    expect(addChildCubit.state.dateOfBirth, dob);
  });

  test('sexChanged updates biological sex in state', () {
    addChildCubit.sexChanged(BiologicalSex.female);
    expect(addChildCubit.state.sex, BiologicalSex.female);
  });

  test('submit emits submitting and then success with created child', () async {
    when(() => mockAddChild(any())).thenAnswer((_) async => Ok(testChild));

    final dob = DateTime(2024, 3, 8);
    addChildCubit.dobChanged(dob);
    addChildCubit.sexChanged(BiologicalSex.male);

    final future = addChildCubit.submit(parentId: 'u_1', name: 'Adam');

    expect(addChildCubit.state.status, SubmitStatus.submitting);

    await future;

    expect(addChildCubit.state.status, SubmitStatus.success);
    expect(addChildCubit.state.createdChild, testChild);
  });
}

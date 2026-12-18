import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mommies_groub/core/result/result.dart';
import 'package:mommies_groub/features/children/domain/entities/child.dart';
import 'package:mommies_groub/features/children/domain/usecases/children_usecases.dart';
import 'package:mommies_groub/features/children/presentation/cubit/children_cubit.dart';

class MockGetChildren extends Mock implements GetChildren {}
class MockUpdateChild extends Mock implements UpdateChild {}
class MockDeleteChild extends Mock implements DeleteChild {}

void main() {
  late MockGetChildren mockGetChildren;
  late MockUpdateChild mockUpdateChild;
  late MockDeleteChild mockDeleteChild;
  late ChildrenCubit cubit;

  final child1 = Child(
    id: 'c1',
    parentId: 'u_1',
    name: 'Adam',
    dateOfBirth: DateTime(2023, 6, 1),
    sex: BiologicalSex.male,
    avatarColorIndex: 0,
    createdAt: DateTime(2026, 1, 1),
  );

  final child2 = Child(
    id: 'c2',
    parentId: 'u_1',
    name: 'Laila',
    dateOfBirth: DateTime(2024, 11, 1),
    sex: BiologicalSex.female,
    avatarColorIndex: 1,
    createdAt: DateTime(2026, 1, 2),
  );

  setUp(() {
    mockGetChildren = MockGetChildren();
    mockUpdateChild = MockUpdateChild();
    mockDeleteChild = MockDeleteChild();
    cubit = ChildrenCubit(
      mockGetChildren,
      updateChildUseCase: mockUpdateChild,
      deleteChildUseCase: mockDeleteChild,
    );
  });

  tearDown(() {
    cubit.close();
  });

  test('load sets children and selects first child by default', () async {
    when(() => mockGetChildren('u_1')).thenAnswer((_) async => Ok([child1, child2]));

    await cubit.load('u_1');

    expect(cubit.state.status, ChildrenStatus.loaded);
    expect(cubit.state.children.length, 2);
    expect(cubit.state.activeChildId, 'c1');
    expect(cubit.state.activeChild?.name, 'Adam');
  });

  test('selectChild updates activeChildId', () async {
    when(() => mockGetChildren('u_1')).thenAnswer((_) async => Ok([child1, child2]));

    await cubit.load('u_1');
    cubit.selectChild('c2');

    expect(cubit.state.activeChildId, 'c2');
    expect(cubit.state.activeChild?.name, 'Laila');
  });

  test('updateChild modifies child in state', () async {
    when(() => mockGetChildren('u_1')).thenAnswer((_) async => Ok([child1]));
    final updated = child1.copyWith(name: 'Adam Junior');
    when(() => mockUpdateChild(updated)).thenAnswer((_) async => Ok(updated));

    await cubit.load('u_1');
    final res = await cubit.updateChild(updated);

    expect(res is Ok, isTrue);
    expect(cubit.state.children.first.name, 'Adam Junior');
  });

  test('deleteChild removes child and reassigns activeChildId', () async {
    when(() => mockGetChildren('u_1')).thenAnswer((_) async => Ok([child1, child2]));
    when(() => mockDeleteChild('c1')).thenAnswer((_) async => const Ok(null));

    await cubit.load('u_1');
    final res = await cubit.deleteChild('c1');

    expect(res is Ok, isTrue);
    expect(cubit.state.children.length, 1);
    expect(cubit.state.children.first.id, 'c2');
    expect(cubit.state.activeChildId, 'c2');
  });
}

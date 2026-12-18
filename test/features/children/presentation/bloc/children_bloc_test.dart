import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mommies_groub/features/children/domain/entities/child.dart';
import 'package:mommies_groub/features/children/domain/repositories/children_repository.dart';
import 'package:mommies_groub/features/children/presentation/bloc/children_bloc.dart';
import 'package:mommies_groub/features/children/presentation/bloc/children_event.dart';
import 'package:mommies_groub/features/children/presentation/bloc/children_state.dart';

class MockChildrenRepository extends Mock implements ChildrenRepository {}

void main() {
  late MockChildrenRepository mockRepo;
  late ChildrenBloc bloc;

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
    mockRepo = MockChildrenRepository();
    bloc = ChildrenBloc(mockRepo);
  });

  tearDown(() => bloc.close());

  test('ChildrenLoadRequested sets children and selects first child by default', () async {
    when(() => mockRepo.getChildren('u_1')).thenAnswer((_) async => [child1, child2]);

    final done = bloc.stream.firstWhere((s) => s.status == ChildrenStatus.loaded);
    bloc.add(const ChildrenLoadRequested('u_1'));
    await done;

    expect(bloc.state.status, ChildrenStatus.loaded);
    expect(bloc.state.children.length, 2);
    expect(bloc.state.activeChildId, 'c1');
    expect(bloc.state.activeChild?.name, 'Adam');
  });

  test('ChildSelected updates activeChildId', () async {
    when(() => mockRepo.getChildren('u_1')).thenAnswer((_) async => [child1, child2]);

    final loaded = bloc.stream.firstWhere((s) => s.status == ChildrenStatus.loaded);
    bloc.add(const ChildrenLoadRequested('u_1'));
    await loaded;

    final selected = bloc.stream.first;
    bloc.add(const ChildSelected('c2'));
    await selected;

    expect(bloc.state.activeChildId, 'c2');
    expect(bloc.state.activeChild?.name, 'Laila');
  });

  test('ChildUpdated modifies child in state', () async {
    when(() => mockRepo.getChildren('u_1')).thenAnswer((_) async => [child1]);
    final updated = child1.copyWith(name: 'Adam Junior');
    when(() => mockRepo.updateChild(updated)).thenAnswer((_) async => updated);

    final loaded = bloc.stream.firstWhere((s) => s.status == ChildrenStatus.loaded);
    bloc.add(const ChildrenLoadRequested('u_1'));
    await loaded;

    final updatedDone = bloc.stream.first;
    bloc.add(ChildUpdated(updated));
    await updatedDone;

    expect(bloc.state.children.first.name, 'Adam Junior');
  });

  test('ChildDeleted removes child and reassigns activeChildId', () async {
    when(() => mockRepo.getChildren('u_1')).thenAnswer((_) async => [child1, child2]);
    when(() => mockRepo.deleteChild('c1')).thenAnswer((_) async {});

    final loaded = bloc.stream.firstWhere((s) => s.status == ChildrenStatus.loaded);
    bloc.add(const ChildrenLoadRequested('u_1'));
    await loaded;

    final deletedDone = bloc.stream.first;
    bloc.add(const ChildDeleted('c1'));
    await deletedDone;

    expect(bloc.state.children.length, 1);
    expect(bloc.state.children.first.id, 'c2');
    expect(bloc.state.activeChildId, 'c2');
  });
}

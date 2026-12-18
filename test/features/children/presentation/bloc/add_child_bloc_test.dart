import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mommies_groub/core/utils/app_types.dart';
import 'package:mommies_groub/features/children/domain/entities/child.dart';
import 'package:mommies_groub/features/children/domain/repositories/children_repository.dart';
import 'package:mommies_groub/features/children/presentation/bloc/add_child_bloc.dart';
import 'package:mommies_groub/features/children/presentation/bloc/add_child_event.dart';

class MockChildrenRepository extends Mock implements ChildrenRepository {}

void main() {
  late MockChildrenRepository mockRepo;
  late AddChildBloc addChildBloc;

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
    mockRepo = MockChildrenRepository();
    addChildBloc = AddChildBloc(mockRepo);
  });

  tearDown(() => addChildBloc.close());

  test('initial state has idle status and null fields', () {
    expect(addChildBloc.state.status, SubmitStatus.idle);
    expect(addChildBloc.state.dateOfBirth, isNull);
    expect(addChildBloc.state.sex, isNull);
  });

  test('AddChildDobChanged updates dateOfBirth in state', () async {
    final dob = DateTime(2024, 3, 8);
    final done = addChildBloc.stream.first;
    addChildBloc.add(AddChildDobChanged(dob));
    await done;

    expect(addChildBloc.state.dateOfBirth, dob);
  });

  test('AddChildSexChanged updates biological sex in state', () async {
    final done = addChildBloc.stream.first;
    addChildBloc.add(const AddChildSexChanged(BiologicalSex.female));
    await done;

    expect(addChildBloc.state.sex, BiologicalSex.female);
  });

  test('AddChildSubmitted emits submitting and then success with created child', () async {
    when(() => mockRepo.addChild(any())).thenAnswer((_) async => testChild);

    final dob = DateTime(2024, 3, 8);
    addChildBloc.add(AddChildDobChanged(dob));
    addChildBloc.add(const AddChildSexChanged(BiologicalSex.male));
    await Future<void>.delayed(Duration.zero);

    final statuses = <SubmitStatus>[];
    final sub = addChildBloc.stream.listen((s) => statuses.add(s.status));

    addChildBloc.add(const AddChildSubmitted(parentId: 'u_1', name: 'Adam'));
    await Future<void>.delayed(Duration.zero);
    await Future<void>.delayed(Duration.zero);
    await sub.cancel();

    expect(statuses, [SubmitStatus.submitting, SubmitStatus.success]);
    expect(addChildBloc.state.createdChild, testChild);
  });
}

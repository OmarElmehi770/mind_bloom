import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mommies_groub/core/storage/local_storage_service.dart';
import 'package:mommies_groub/core/utils/age_calculator.dart';
import 'package:mommies_groub/core/utils/app_types.dart';
import 'package:mommies_groub/features/auth/data/datasources/auth_local_data_source.dart';
import 'package:mommies_groub/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:mommies_groub/features/auth/data/models/user_model.dart';
import 'package:mommies_groub/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:mommies_groub/features/calendar/data/datasources/calendar_local_data_source.dart';
import 'package:mommies_groub/features/calendar/data/repositories/calendar_repository_impl.dart';
import 'package:mommies_groub/features/calendar/domain/entities/calendar_event.dart';
import 'package:mommies_groub/features/children/data/datasources/children_remote_data_source.dart';
import 'package:mommies_groub/features/children/data/datasources/milestones_remote_data_source.dart';
import 'package:mommies_groub/features/children/data/datasources/observations_remote_data_source.dart';
import 'package:mommies_groub/features/children/data/models/child_model.dart';
import 'package:mommies_groub/features/children/data/models/milestone_model.dart';
import 'package:mommies_groub/features/children/data/models/observation_model.dart';
import 'package:mommies_groub/features/children/data/repositories/children_repository_impl.dart';
import 'package:mommies_groub/features/children/data/repositories/milestones_repository_impl.dart';
import 'package:mommies_groub/features/children/data/repositories/observations_repository_impl.dart';
import 'package:mommies_groub/features/children/domain/entities/child.dart';
import 'package:mommies_groub/features/children/domain/entities/milestone.dart';
import 'package:mommies_groub/features/children/domain/repositories/children_repository.dart';

class MockAuthLocal extends Mock implements AuthLocalDataSource {}

class MockAuthRemote extends Mock implements AuthRemoteDataSource {}

class MockChildrenRemote extends Mock implements ChildrenRemoteDataSource {}

class MockMilestonesRemote extends Mock implements MilestonesRemoteDataSource {}

class MockObservationsRemote extends Mock implements ObservationsRemoteDataSource {}

void main() {
  late Directory tempDir;
  late LocalStorageService storage;

  setUp(() async {
    tempDir = Directory.systemTemp.createTempSync('mindbloom_offline_test_');
    Hive.init(tempDir.path);
    storage = LocalStorageService();
    await storage.init();
  });

  tearDown(() async {
    await Hive.close();
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  });

  test('AuthRepositoryImpl caches user on login and restores from Hive when offline', () async {
    final local = MockAuthLocal();
    final remote = MockAuthRemote();
    final repo = AuthRepositoryImpl(remote: remote, local: local, storage: storage);

    final userModel = UserModel(
      id: 'parent-1',
      fullName: 'Nora Bennett',
      email: 'nora@example.test',
      createdAt: DateTime.utc(2026, 1, 1),
    );
    when(() => remote.login('nora@example.test', 'Password123!'))
        .thenAnswer((_) async => AuthResponseModel(token: 'jwt-1', user: userModel));
    when(() => local.saveToken('jwt-1')).thenAnswer((_) async {});

    final loggedIn = await repo.login(
      email: 'nora@example.test',
      password: 'Password123!',
    );
    expect(loggedIn.fullName, 'Nora Bennett');

    // Simulate offline on app restart (token still exists, remote.me throws network error)
    when(() => local.readToken()).thenAnswer((_) async => 'jwt-1');
    when(() => remote.me('jwt-1')).thenThrow(
      Exception('Unable to connect to MindBloom. Please check your internet connection and try again.'),
    );

    final restored = await repo.currentUser();
    expect(restored, isNotNull);
    expect(restored!.id, 'parent-1');
    expect(restored.email, 'nora@example.test');
  });

  test('ChildrenRepositoryImpl caches children and supports offline add/read', () async {
    final remote = MockChildrenRemote();
    final repo = ChildrenRepositoryImpl(remote, storage);

    final childModel = ChildModel(
      id: 'child-1',
      parentId: 'parent-1',
      name: 'Liam',
      dateOfBirth: DateTime(2021, 5, 10),
      sex: 'male',
      avatarColorIndex: 0,
      createdAt: DateTime.utc(2026, 1, 1),
    );

    when(() => remote.fetchChildren('parent-1')).thenAnswer((_) async => [childModel]);
    final onlineChildren = await repo.getChildren('parent-1');
    expect(onlineChildren.length, 1);

    // Offline read returns cached child
    when(() => remote.fetchChildren('parent-1')).thenThrow(
      Exception('Unable to connect to MindBloom.'),
    );
    final offlineChildren = await repo.getChildren('parent-1');
    expect(offlineChildren.length, 1);
    expect(offlineChildren.first.name, 'Liam');

    // Offline add stores locally in Hive
    registerFallbackValue(childModel);
    when(() => remote.createChild(any())).thenThrow(
      Exception('Unable to connect to MindBloom.'),
    );
    final added = await repo.addChild(NewChild(
      parentId: 'parent-1',
      name: 'Zain',
      dateOfBirth: DateTime(2023, 3, 15),
      sex: BiologicalSex.male,
    ));
    expect(added.name, 'Zain');

    final afterOfflineAdd = await repo.getChildren('parent-1');
    expect(afterOfflineAdd.length, 2);
  });

  test('MilestonesRepositoryImpl caches milestones and toggles offline in Hive', () async {
    final remote = MockMilestonesRemote();
    final repo = MilestonesRepositoryImpl(remote, storage);

    const m1 = MilestoneModel(
      id: 'ms-1',
      ageBand: AgeBand.toddler,
      domain: MilestoneDomain.speech,
      title: 'First words',
      description: 'Says 3 words',
      completedChildIds: [],
      achieved: false,
    );

    when(() => remote.fetchMilestonesForChild('child-1')).thenAnswer((_) async => [m1]);
    final loaded = await repo.getMilestonesForChild('child-1');
    expect(loaded.first.isCompleted, isFalse);

    // Offline toggle updates Hive cache
    when(() => remote.toggleMilestoneCompletion('ms-1', 'child-1', true)).thenThrow(
      Exception('Unable to connect to MindBloom.'),
    );
    final toggled = await repo.toggleMilestone(
      milestoneId: 'ms-1',
      childId: 'child-1',
      completed: true,
    );
    expect(toggled.isCompleted, isTrue);

    when(() => remote.fetchMilestonesForChild('child-1')).thenThrow(
      Exception('Unable to connect to MindBloom.'),
    );
    final cachedAfterToggle = await repo.getMilestonesForChild('child-1');
    expect(cachedAfterToggle.first.isCompleted, isTrue);
  });

  test('ObservationsRepositoryImpl caches observations and adds/deletes offline', () async {
    final remote = MockObservationsRemote();
    final repo = ObservationsRepositoryImpl(remote, storage);

    final obsModel = ObservationModel(
      id: 'obs-1',
      childId: 'child-1',
      category: 'Sleep',
      note: 'Slept 10 hours',
      createdAt: DateTime.utc(2026, 12, 1),
    );

    when(() => remote.fetchObservations('child-1')).thenAnswer((_) async => [obsModel]);
    final loaded = await repo.getObservationsForChild('child-1');
    expect(loaded.length, 1);

    registerFallbackValue(obsModel);
    when(() => remote.createObservation(any())).thenThrow(
      Exception('Unable to connect to MindBloom.'),
    );
    final added = await repo.addObservation(
      childId: 'child-1',
      category: 'Language',
      note: 'Said new sentence',
    );
    expect(added.note, 'Said new sentence');

    when(() => remote.fetchObservations('child-1')).thenThrow(
      Exception('Unable to connect to MindBloom.'),
    );
    final offlineList = await repo.getObservationsForChild('child-1');
    expect(offlineList.length, 2);

    when(() => remote.deleteObservation(added.id)).thenThrow(
      Exception('Deleting saved observations is not supported by the server yet.'),
    );
    await repo.deleteObservation(added.id);
    final afterDelete = await repo.getObservationsForChild('child-1');
    expect(afterDelete.length, 1);
  });

  test('CalendarRepositoryImpl persists reminders in Hive calendar_box', () async {
    final repo = CalendarRepositoryImpl(CalendarLocalDataSourceImpl(storage));

    final created = await repo.addReminder(NewCalendarReminder(
      childId: 'child-1',
      childName: 'Liam',
      title: 'Give Vitamin D',
      startTime: DateTime(2026, 12, 24, 10, 0),
    ));
    expect(created.type, CalendarEntryType.reminder);

    // Re-instantiate repository against the same Hive storage to verify persistence
    final freshRepo = CalendarRepositoryImpl(CalendarLocalDataSourceImpl(storage));
    final events = await freshRepo.getEvents(childId: 'child-1');
    expect(events.length, 1);
    expect(events.first.title, 'Give Vitamin D');

    await freshRepo.completeEvent(eventId: created.id, childId: 'child-1');
    final completedList = await freshRepo.getEvents(childId: 'child-1');
    expect(completedList.first.isCompleted, isTrue);

    await freshRepo.deleteReminder(created.id);
    expect(await freshRepo.getEvents(childId: 'child-1'), isEmpty);
  });
}

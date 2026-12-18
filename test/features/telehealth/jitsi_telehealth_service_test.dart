import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jitsi_meet_flutter_sdk/jitsi_meet_flutter_sdk.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mommies_groub/app/di/injection.dart';
import 'package:mommies_groub/features/auth/domain/entities/app_user.dart';
import 'package:mommies_groub/features/auth/domain/usecases/auth_usecases.dart';
import 'package:mommies_groub/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:mommies_groub/features/specialists/domain/entities/booking.dart';
import 'package:mommies_groub/features/telehealth/services/jitsi_telehealth_service.dart';

class _MockGetCurrentUser extends Mock implements GetCurrentUser {}

class _MockLogoutUser extends Mock implements LogoutUser {}

Booking _makeBooking({
  String id = 'cmwsbmnh2000mmy0pl1ssg5z8',
  String specialistName = 'Dr. Ahmed Fathy',
  String? meetingLink,
}) {
  return Booking(
    id: id,
    specialistId: 'spec-1',
    specialistName: specialistName,
    specialistTitle: 'Pediatric Psychology',
    specialistAvatarInitials: 'AF',
    childId: 'child-1',
    childName: 'Zain Bennett',
    dateTime: DateTime.utc(2026, 11, 25, 14, 0),
    format: 'telehealth',
    feeEgp: 350,
    paymentMethod: 'EGP Escrow',
    paymentStatus: PaymentStatus.escrowHeld,
    status: BookingStatus.confirmed,
    meetingLink: meetingLink,
  );
}

AppUser _makeMother() {
  return AppUser(
    id: 'user-1',
    fullName: 'Sara Hassan',
    email: 'sara.hassan@example.com',
    createdAt: DateTime.utc(2026, 1, 1),
  );
}

void main() {
  group('JitsiTelehealthService.resolveRoomAndServer & resolveFallbackUrl', () {
    test('builds meet.jit.si and mindbloom-<bookingId> when URL is null', () {
      final resolved = JitsiTelehealthService.resolveRoomAndServer(
        bookingId: 'cmwsbmnh2000mmy0pl1ssg5z8',
      );
      expect(resolved.serverUrl, 'https://meet.jit.si');
      expect(resolved.room, 'mindbloom-cmwsbmnh2000mmy0pl1ssg5z8');
      expect(
        JitsiTelehealthService.resolveFallbackUrl(
          bookingId: 'cmwsbmnh2000mmy0pl1ssg5z8',
        ),
        'https://meet.jit.si/mindbloom-cmwsbmnh2000mmy0pl1ssg5z8',
      );
    });

    test('extracts serverURL and room cleanly from booking.resolvedMeetingUrl', () {
      final booking = _makeBooking();
      final resolved = JitsiTelehealthService.resolveRoomAndServer(
        bookingId: booking.id,
        meetingUrl: booking.resolvedMeetingUrl,
      );
      expect(resolved.serverUrl, 'https://meet.jit.si');
      expect(resolved.room, 'mindbloom-cmwsbmnh2000mmy0pl1ssg5z8');
    });

    test('supports custom Jitsi server origin and room path', () {
      final resolved = JitsiTelehealthService.resolveRoomAndServer(
        bookingId: 'bk_99',
        meetingUrl: 'https://video.example.org/rooms/custom-room/',
      );
      expect(resolved.serverUrl, 'https://video.example.org');
      expect(resolved.room, 'custom-room');
      expect(
        JitsiTelehealthService.resolveFallbackUrl(
          bookingId: 'bk_99',
          meetingUrl: 'https://video.example.org/rooms/custom-room/',
        ),
        'https://video.example.org/custom-room',
      );
    });

    test('ignores legacy telehealth.mindbloom.app placeholder URL', () {
      final resolved = JitsiTelehealthService.resolveRoomAndServer(
        bookingId: 'bk_123',
        meetingUrl: 'https://telehealth.mindbloom.app/room/bk_123',
      );
      expect(resolved.serverUrl, 'https://meet.jit.si');
      expect(resolved.room, 'mindbloom-bk_123');
    });

    test('does not double-prefix bookingId already starting with mindbloom-', () {
      final resolved = JitsiTelehealthService.resolveRoomAndServer(
        bookingId: 'mindbloom-bk_42',
      );
      expect(resolved.serverUrl, 'https://meet.jit.si');
      expect(resolved.room, 'mindbloom-bk_42');
    });
  });

  group('JitsiTelehealthService.buildOptions', () {
    final service = JitsiTelehealthService();

    test('populates userInfo, configOverrides, and strict bool featureFlags', () {
      final options = service.buildOptions(
        bookingId: 'bk_100',
        specialistName: 'Dr. Ahmed Fathy',
        user: _makeMother(),
      );

      expect(options.serverURL, 'https://meet.jit.si');
      expect(options.room, 'mindbloom-bk_100');
      expect(options.userInfo?.displayName, 'Sara Hassan');
      expect(options.userInfo?.email, 'sara.hassan@example.com');

      expect(options.configOverrides, {
        'startWithAudioMuted': false,
        'startWithVideoMuted': false,
        'subject': 'MindBloom Telehealth • Dr. Ahmed Fathy',
        'prejoinPageEnabled': true,
      });

      final flags = options.featureFlags!;
      expect(flags['android.screensharing.enabled'], isTrue);
      expect(flags['ios.screensharing.enabled'], isTrue);
      expect(flags['raise-hand.enabled'], isTrue);
      expect(flags['chat.enabled'], isTrue);
      expect(flags['tile-view.enabled'], isTrue);
      expect(flags['pip.enabled'], isTrue);
      expect(flags['audio-mute.enabled'], isTrue);
      expect(flags['video-mute.enabled'], isTrue);
      expect(flags['toolbox.enabled'], isTrue);
      expect(flags['prejoinpage.enabled'], isTrue);
      expect(flags['welcomepage.enabled'], isFalse);
      expect(flags['unsaferoomwarning.enabled'], isFalse);
      expect(flags['invite.enabled'], isFalse);
      expect(flags.values.every((value) => value is bool), isTrue);
    });

    test('falls back safely when user and specialistName are absent', () {
      final options = service.buildOptions(bookingId: 'bk_default');

      expect(options.userInfo?.displayName, 'MindBloom Mother');
      expect(options.userInfo?.email, isNull);
      expect(
        options.configOverrides?['subject'],
        'MindBloom Telehealth Consultation',
      );
    });
  });

  group('JitsiTelehealthService.buildEventListener', () {
    test('logs lifecycle events and forwards callbacks', () {
      final logs = <String>[];
      var joinedCalled = false;
      var terminatedCalled = false;
      var closedCalled = false;

      final service = JitsiTelehealthService(logger: logs.add);
      final listener = service.buildEventListener(
        onConferenceJoined: () => joinedCalled = true,
        onConferenceTerminated: () => terminatedCalled = true,
        onReadyToClose: () => closedCalled = true,
      );

      listener.conferenceJoined?.call('https://meet.jit.si/mindbloom-bk_1');
      listener.participantJoined?.call(
        'doctor@example.com',
        'Dr. Mona',
        'moderator',
        'part_1',
      );
      listener.participantLeft?.call('part_1');
      listener.conferenceTerminated?.call(
        'https://meet.jit.si/mindbloom-bk_1',
        null,
      );
      listener.readyToClose?.call();

      expect(joinedCalled, isTrue);
      expect(terminatedCalled, isTrue);
      expect(closedCalled, isTrue);
      expect(logs, hasLength(5));
      expect(logs[0], contains('conferenceJoined'));
      expect(logs[1], contains('participantJoined'));
      expect(logs[2], contains('participantLeft'));
      expect(logs[3], contains('conferenceTerminated'));
      expect(logs[4], contains('readyToClose'));
    });
  });

  group('JitsiTelehealthService.joinBooking & platform fallbacks', () {
    late AuthCubit authCubit;

    setUp(() {
      authCubit = AuthCubit(_MockGetCurrentUser(), _MockLogoutUser())
        ..authenticated(_makeMother());
    });

    tearDown(() async {
      await authCubit.close();
      if (sl.isRegistered<JitsiTelehealthService>()) {
        sl.unregister<JitsiTelehealthService>();
      }
    });

    testWidgets(
      'joins natively on supported mobile platforms using AuthCubit mother info',
      (tester) async {
        JitsiMeetConferenceOptions? capturedOptions;
        JitsiMeetEventListener? capturedListener;
        String? fallbackUrl;
        final logs = <String>[];

        final service = JitsiTelehealthService(
          isNativeSupported: () => true,
          joinHandler: (options, listener) async {
            capturedOptions = options;
            capturedListener = listener;
          },
          fallbackLauncher: (context, url) async {
            fallbackUrl = url;
            return true;
          },
          logger: logs.add,
        );
        sl.registerSingleton<JitsiTelehealthService>(service);

        late bool result;
        final booking = _makeBooking();

        await tester.pumpWidget(
          BlocProvider<AuthCubit>.value(
            value: authCubit,
            child: MaterialApp(
              home: Scaffold(
                body: Builder(
                  builder: (context) => ElevatedButton(
                    onPressed: () async {
                      result = await JitsiTelehealthService.resolve().joinBooking(
                        context,
                        booking: booking,
                      );
                    },
                    child: const Text('Join Telehealth'),
                  ),
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('Join Telehealth'));
        await tester.pump();

        expect(result, isTrue);
        expect(fallbackUrl, isNull);
        expect(capturedOptions?.serverURL, 'https://meet.jit.si');
        expect(capturedOptions?.room, 'mindbloom-cmwsbmnh2000mmy0pl1ssg5z8');
        expect(capturedOptions?.userInfo?.displayName, 'Sara Hassan');
        expect(capturedOptions?.userInfo?.email, 'sara.hassan@example.com');
        expect(capturedListener, isNotNull);
      },
    );

    testWidgets(
      'uses browser fallback on Web or unsupported platforms',
      (tester) async {
        var joinCalled = false;
        String? launchedFallbackUrl;
        final logs = <String>[];

        final service = JitsiTelehealthService(
          isNativeSupported: () => false,
          joinHandler: (_, _) async {
            joinCalled = true;
          },
          fallbackLauncher: (context, url) async {
            launchedFallbackUrl = url;
            return true;
          },
          logger: logs.add,
        );

        late bool result;
        final booking = _makeBooking(id: 'bk_web');

        await tester.pumpWidget(
          BlocProvider<AuthCubit>.value(
            value: authCubit,
            child: MaterialApp(
              home: Scaffold(
                body: Builder(
                  builder: (context) => ElevatedButton(
                    onPressed: () async {
                      result = await service.joinBooking(
                        context,
                        booking: booking,
                      );
                    },
                    child: const Text('Join Telehealth'),
                  ),
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('Join Telehealth'));
        await tester.pump();

        expect(result, isTrue);
        expect(joinCalled, isFalse);
        expect(launchedFallbackUrl, 'https://meet.jit.si/mindbloom-bk_web');
        expect(logs.single, contains('unsupported'));
      },
    );

    testWidgets(
      'falls back cleanly when native Jitsi SDK throws UnsupportedError or MissingPluginException',
      (tester) async {
        for (final error in <Object>[
          UnsupportedError('Web not supported'),
          MissingPluginException('jitsi_meet_flutter_sdk'),
        ]) {
          String? launchedFallbackUrl;
          final logs = <String>[];

          final service = JitsiTelehealthService(
            isNativeSupported: () => true,
            joinHandler: (_, _) async => throw error,
            fallbackLauncher: (context, url) async {
              launchedFallbackUrl = url;
              return true;
            },
            logger: logs.add,
          );

          late bool result;

          await tester.pumpWidget(
            BlocProvider<AuthCubit>.value(
              value: authCubit,
              child: MaterialApp(
                home: Scaffold(
                  body: Builder(
                    builder: (context) => ElevatedButton(
                      onPressed: () async {
                        result = await service.joinSession(
                          context,
                          bookingId: 'bk_err',
                          specialistName: 'Dr. Omar Haddad',
                        );
                      },
                      child: const Text('Join Telehealth'),
                    ),
                  ),
                ),
              ),
            ),
          );

          await tester.tap(find.text('Join Telehealth'));
          await tester.pump();

          expect(result, isTrue);
          expect(launchedFallbackUrl, 'https://meet.jit.si/mindbloom-bk_err');
          expect(logs.single, contains('falling back to browser'));
        }
      },
    );
  });
}

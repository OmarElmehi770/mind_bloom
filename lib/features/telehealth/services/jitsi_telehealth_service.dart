import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:jitsi_meet_flutter_sdk/jitsi_meet_flutter_sdk.dart';

import '../../../app/di/injection.dart';
import '../../auth/domain/entities/app_user.dart';
import '../../auth/presentation/cubit/auth_cubit.dart';
import '../../specialists/domain/entities/booking.dart';
import '../utils/telehealth_launcher.dart';

typedef JitsiJoinHandler = Future<void> Function(
  JitsiMeetConferenceOptions options,
  JitsiMeetEventListener? listener,
);

typedef PlatformSupportChecker = bool Function();

typedef FallbackUrlLauncher = Future<bool> Function(
  BuildContext context,
  String url,
);

typedef TelehealthLogger = void Function(String message);

/// Embeds Jitsi Meet telehealth consultations in-app on Android/iOS via
/// [jitsi_meet_flutter_sdk] with browser fallback on Web or unsupported hosts.
class JitsiTelehealthService {
  JitsiTelehealthService({
    JitsiJoinHandler? joinHandler,
    PlatformSupportChecker? isNativeSupported,
    FallbackUrlLauncher? fallbackLauncher,
    TelehealthLogger? logger,
  })  : _joinHandler = joinHandler ?? _defaultJoinHandler,
        _isNativeSupported = isNativeSupported ?? _defaultIsNativeSupported,
        _fallbackLauncher = fallbackLauncher ?? _defaultFallbackLauncher,
        _logger = logger ?? _defaultLogger;

  static const String defaultServerUrl = 'https://meet.jit.si';
  static const String defaultRoomPrefix = 'mindbloom-';

  final JitsiJoinHandler _joinHandler;
  final PlatformSupportChecker _isNativeSupported;
  final FallbackUrlLauncher _fallbackLauncher;
  final TelehealthLogger _logger;

  /// Resolves the shared DI instance when configured, or creates a fresh one.
  static JitsiTelehealthService resolve() =>
      sl.isRegistered<JitsiTelehealthService>()
          ? sl<JitsiTelehealthService>()
          : JitsiTelehealthService();

  static Future<void> _defaultJoinHandler(
    JitsiMeetConferenceOptions options,
    JitsiMeetEventListener? listener,
  ) async {
    await JitsiMeet().join(options, listener);
  }

  static bool _defaultIsNativeSupported() {
    if (kIsWeb) return false;
    return defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS;
  }

  static Future<bool> _defaultFallbackLauncher(
    BuildContext context,
    String url,
  ) =>
      TelehealthLauncher.launchMeetingUrl(context, url: url);

  static void _defaultLogger(String message) => debugPrint(message);

  /// Extracts a clean `(serverUrl, room)` pair from [meetingUrl] or constructs
  /// `https://meet.jit.si` + `mindbloom-<bookingId>` when unavailable/legacy.
  static ({String serverUrl, String room}) resolveRoomAndServer({
    required String bookingId,
    String? meetingUrl,
  }) {
    final trimmedUrl = meetingUrl?.trim();
    if (trimmedUrl != null && trimmedUrl.isNotEmpty) {
      final uri = Uri.tryParse(trimmedUrl);
      if (uri != null &&
          (uri.scheme == 'http' || uri.scheme == 'https') &&
          uri.authority.isNotEmpty &&
          !uri.host.contains('telehealth.mindbloom.app')) {
        final segments = uri.pathSegments.where((s) => s.isNotEmpty).toList();
        if (segments.isNotEmpty) {
          return (
            serverUrl: '${uri.scheme}://${uri.authority}',
            room: segments.last,
          );
        }
      }
    }

    final cleanId = bookingId.trim();
    final room = cleanId.startsWith(defaultRoomPrefix)
        ? cleanId
        : '$defaultRoomPrefix$cleanId';
    return (serverUrl: defaultServerUrl, room: room);
  }

  /// Resolves the full HTTPS fallback URL for browser launch.
  static String resolveFallbackUrl({
    required String bookingId,
    String? meetingUrl,
  }) {
    final resolved = resolveRoomAndServer(
      bookingId: bookingId,
      meetingUrl: meetingUrl,
    );
    return '${resolved.serverUrl}/${resolved.room}';
  }

  /// Builds Jitsi conference options, user identity, overrides, and flags.
  JitsiMeetConferenceOptions buildOptions({
    required String bookingId,
    String? meetingUrl,
    String? specialistName,
    AppUser? user,
  }) {
    final resolved = resolveRoomAndServer(
      bookingId: bookingId,
      meetingUrl: meetingUrl,
    );
    final rawName = user?.fullName.trim();
    final displayName =
        (rawName != null && rawName.isNotEmpty) ? rawName : 'MindBloom Mother';
    final rawEmail = user?.email.trim();
    final email = (rawEmail != null && rawEmail.isNotEmpty) ? rawEmail : null;
    final rawSpec = specialistName?.trim();
    final subject = (rawSpec != null && rawSpec.isNotEmpty)
        ? 'MindBloom Telehealth • $rawSpec'
        : 'MindBloom Telehealth Consultation';

    return JitsiMeetConferenceOptions(
      serverURL: resolved.serverUrl,
      room: resolved.room,
      configOverrides: <String, Object?>{
        'startWithAudioMuted': false,
        'startWithVideoMuted': false,
        'subject': subject,
        'prejoinPageEnabled': true,
      },
      featureFlags: <String, Object?>{
        FeatureFlags.androidScreenSharingEnabled: true,
        FeatureFlags.iosScreenSharingEnabled: true,
        FeatureFlags.raiseHandEnabled: true,
        FeatureFlags.chatEnabled: true,
        FeatureFlags.tileViewEnabled: true,
        FeatureFlags.pipEnabled: true,
        FeatureFlags.audioMuteButtonEnabled: true,
        FeatureFlags.videoMuteEnabled: true,
        FeatureFlags.toolboxEnabled: true,
        FeatureFlags.preJoinPageEnabled: true,
        FeatureFlags.welcomePageEnabled: false,
        FeatureFlags.unsafeRoomWarningEnabled: false,
        FeatureFlags.inviteEnabled: false,
      },
      userInfo: JitsiMeetUserInfo(
        displayName: displayName,
        email: email,
      ),
    );
  }

  /// Builds a [JitsiMeetEventListener] logging core conference lifecycle events.
  JitsiMeetEventListener buildEventListener({
    VoidCallback? onConferenceJoined,
    VoidCallback? onConferenceTerminated,
    VoidCallback? onReadyToClose,
  }) {
    return JitsiMeetEventListener(
      conferenceJoined: (url) {
        _logger('[JitsiTelehealth] conferenceJoined: $url');
        onConferenceJoined?.call();
      },
      conferenceTerminated: (url, error) {
        _logger('[JitsiTelehealth] conferenceTerminated: $url, error: $error');
        onConferenceTerminated?.call();
      },
      participantJoined: (email, name, role, participantId) {
        _logger(
          '[JitsiTelehealth] participantJoined: name=$name, role=$role, id=$participantId',
        );
      },
      participantLeft: (participantId) {
        _logger('[JitsiTelehealth] participantLeft: id=$participantId');
      },
      readyToClose: () {
        _logger('[JitsiTelehealth] readyToClose');
        onReadyToClose?.call();
      },
    );
  }

  AppUser? _resolveCurrentUser(BuildContext context) {
    try {
      final blocUser = BlocProvider.of<AuthCubit>(context, listen: false).state.user;
      if (blocUser != null) return blocUser;
    } catch (_) {
      // Isolated widget trees may not provide AuthCubit above the button.
    }
    if (sl.isRegistered<AuthCubit>()) {
      return sl<AuthCubit>().state.user;
    }
    return null;
  }

  /// Joins an in-app Jitsi telehealth call for [booking].
  Future<bool> joinBooking(
    BuildContext context, {
    required Booking booking,
    AppUser? userOverride,
    JitsiMeetEventListener? listener,
  }) {
    return joinSession(
      context,
      bookingId: booking.id,
      meetingUrl: booking.resolvedMeetingUrl,
      specialistName: booking.specialistName,
      userOverride: userOverride,
      listener: listener,
    );
  }

  /// Joins an in-app Jitsi telehealth call by [bookingId] / [meetingUrl].
  Future<bool> joinSession(
    BuildContext context, {
    required String bookingId,
    String? meetingUrl,
    String? specialistName,
    AppUser? userOverride,
    JitsiMeetEventListener? listener,
  }) async {
    final fallbackUrl = resolveFallbackUrl(
      bookingId: bookingId,
      meetingUrl: meetingUrl,
    );

    if (!_isNativeSupported()) {
      _logger(
        '[JitsiTelehealth] Native SDK unsupported on this platform; opening fallback URL: $fallbackUrl',
      );
      return _fallbackLauncher(context, fallbackUrl);
    }

    final user = userOverride ?? _resolveCurrentUser(context);
    final options = buildOptions(
      bookingId: bookingId,
      meetingUrl: meetingUrl,
      specialistName: specialistName,
      user: user,
    );
    final eventListener = listener ?? buildEventListener();

    try {
      await _joinHandler(options, eventListener);
      return true;
    } catch (error) {
      _logger(
        '[JitsiTelehealth] Native SDK join failed ($error); falling back to browser: $fallbackUrl',
      );
      if (context.mounted) {
        return _fallbackLauncher(context, fallbackUrl);
      }
      return false;
    }
  }
}

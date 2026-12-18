import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/theme/app_colors.dart';

typedef ExternalUrlLauncher = Future<bool> Function(Uri uri);

/// Launches telehealth Jitsi Meet sessions in the device browser / Jitsi app.
abstract final class TelehealthLauncher {
  static Future<bool> launchMeetingUrl(
    BuildContext context, {
    required String url,
    ExternalUrlLauncher? launcher,
  }) async {
    final uri = Uri.tryParse(url.trim());
    if (uri == null || !uri.hasScheme) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Invalid telehealth meeting link.'),
            backgroundColor: AppColors.error,
          ),
        );
      }
      return false;
    }

    try {
      final launched = launcher != null
          ? await launcher(uri)
          : await _launchDefault(uri);
      if (!launched && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Could not open meeting link: $url'),
            backgroundColor: AppColors.error,
          ),
        );
      }
      return launched;
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Could not open meeting link: $url'),
            backgroundColor: AppColors.error,
          ),
        );
      }
      return false;
    }
  }

  static Future<bool> _launchDefault(Uri uri) async {
    if (await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      return true;
    }
    return launchUrl(uri, mode: LaunchMode.platformDefault);
  }
}

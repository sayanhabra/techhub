import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

/// Outcome of an explicit user-triggered smart QR action.
enum QrActionOutcome {
  success,
  unavailable,
  failed,
}

/// Safe wrapper around `Clipboard`, `share_plus`, and `url_launcher`.
///
/// External URIs are ONLY launched when explicitly requested by the user —
/// never automatically on scan detection.
class QrSmartActionService {
  const QrSmartActionService();

  Future<void> copyText(String text) {
    return Clipboard.setData(ClipboardData(text: text));
  }

  Future<QrActionOutcome> shareText(String text, {String? subject}) async {
    try {
      await SharePlus.instance.share(
        ShareParams(text: text, subject: subject),
      );
      return QrActionOutcome.success;
    } catch (_) {
      return QrActionOutcome.failed;
    }
  }

  Future<QrActionOutcome> launchExternalUri(Uri uri) async {
    try {
      final supported = await canLaunchUrl(uri);
      if (!supported) return QrActionOutcome.unavailable;
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      return launched ? QrActionOutcome.success : QrActionOutcome.failed;
    } catch (_) {
      return QrActionOutcome.failed;
    }
  }
}

import 'package:techhub_app/features/qr_barcode/domain/enums/qr_content_type.dart';

/// Detects semantic [QrContentType] from scanned raw QR payload strings.
abstract final class QrPayloadClassifier {
  static const List<String> _socialHosts = [
    'instagram.com',
    'facebook.com',
    'fb.com',
    'x.com',
    'twitter.com',
    'linkedin.com',
    'youtube.com',
    'youtu.be',
    'tiktok.com',
    'github.com',
    'threads.net',
    'snapchat.com',
  ];

  static QrContentType classify(String rawValue) {
    final trimmed = rawValue.trim();
    if (trimmed.isEmpty) return QrContentType.plainText;

    final upper = trimmed.toUpperCase();
    final lower = trimmed.toLowerCase();

    if (lower.startsWith('upi://pay')) return QrContentType.upiPayment;
    if (upper.startsWith('WIFI:')) return QrContentType.wifi;
    if (upper.startsWith('BEGIN:VCARD')) return QrContentType.vCard;
    if (upper.startsWith('BEGIN:VEVENT') ||
        upper.startsWith('BEGIN:VCALENDAR')) {
      return QrContentType.calendarEvent;
    }
    if (lower.startsWith('tel:')) return QrContentType.phone;
    if (lower.startsWith('mailto:')) return QrContentType.email;
    if (upper.startsWith('SMSTO:') || lower.startsWith('sms:')) {
      return QrContentType.sms;
    }
    if (lower.startsWith('geo:')) return QrContentType.geoLocation;

    final uri = Uri.tryParse(trimmed);
    if (uri != null && (uri.scheme == 'http' || uri.scheme == 'https')) {
      final host = uri.host.toLowerCase();
      for (final social in _socialHosts) {
        if (host == social || host.endsWith('.$social')) {
          return QrContentType.socialProfile;
        }
      }
      return QrContentType.websiteUrl;
    }

    return QrContentType.plainText;
  }
}

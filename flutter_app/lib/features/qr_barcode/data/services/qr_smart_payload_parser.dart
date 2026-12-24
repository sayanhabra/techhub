import 'package:flutter/foundation.dart';
import 'package:techhub_app/features/qr_barcode/data/services/qr_payload_classifier.dart';
import 'package:techhub_app/features/qr_barcode/domain/entities/scan_result_entity.dart';
import 'package:techhub_app/features/qr_barcode/domain/enums/qr_content_type.dart';

/// Parsed structured metadata extracted from a scanned QR/barcode payload.
@immutable
class ParsedScanPayload {
  const ParsedScanPayload({
    required this.contentType,
    required this.rawValue,
    required this.isBarcode,
    this.isSensitive = false,
    this.requiresVerificationWarning = false,
    this.fields = const {},
    this.actionUri,
    this.phoneUri,
    this.emailUri,
    this.smsUri,
    this.mapUri,
    this.webUri,
    this.upiUri,
  });

  final QrContentType contentType;
  final String rawValue;
  final bool isBarcode;
  final bool isSensitive;
  final bool requiresVerificationWarning;

  /// Human-readable key/value details extracted cleanly from the payload.
  final Map<String, String> fields;

  final Uri? actionUri;
  final Uri? phoneUri;
  final Uri? emailUri;
  final Uri? smsUri;
  final Uri? mapUri;
  final Uri? webUri;
  final Uri? upiUri;

  bool get hasAnyExternalAction =>
      webUri != null ||
      phoneUri != null ||
      emailUri != null ||
      smsUri != null ||
      mapUri != null ||
      upiUri != null;
}

/// Pure-Dart parser extracting structured fields and safe action URIs from
/// scanned QR codes and 1D barcodes without ever launching anything automatically.
abstract final class QrSmartPayloadParser {
  static ParsedScanPayload parse(ScanResultEntity result) {
    final raw = result.rawValue.trim();
    final fmtLower = result.detectedFormat.toLowerCase();
    final isBarcode =
        fmtLower.contains('ean') ||
        fmtLower.contains('upc') ||
        fmtLower.contains('code') ||
        fmtLower.contains('itf') ||
        fmtLower.contains('codabar') ||
        fmtLower == 'barcode';

    if (isBarcode) {
      return ParsedScanPayload(
        contentType: QrContentType.plainText,
        rawValue: raw,
        isBarcode: true,
        fields: {'Format': result.detectedFormat, 'Value': raw},
      );
    }

    final type = QrPayloadClassifier.classify(raw);
    return switch (type) {
      QrContentType.websiteUrl ||
      QrContentType.socialProfile => _parseUrl(raw, type),
      QrContentType.phone => _parsePhone(raw),
      QrContentType.email => _parseEmail(raw),
      QrContentType.sms => _parseSms(raw),
      QrContentType.wifi => _parseWifi(raw),
      QrContentType.vCard || QrContentType.businessInfo => _parseVCard(raw),
      QrContentType.upiPayment => _parseUpi(raw),
      QrContentType.geoLocation => _parseGeo(raw),
      QrContentType.calendarEvent => _parseCalendarEvent(raw),
      QrContentType.plainText => ParsedScanPayload(
        contentType: QrContentType.plainText,
        rawValue: raw,
        isBarcode: false,
      ),
    };
  }

  static ParsedScanPayload _parseUrl(String raw, QrContentType type) {
    final uri = Uri.tryParse(raw);
    final validWeb =
        uri != null && (uri.scheme == 'http' || uri.scheme == 'https')
        ? uri
        : null;
    return ParsedScanPayload(
      contentType: type,
      rawValue: raw,
      isBarcode: false,
      requiresVerificationWarning: true,
      fields: {if (validWeb != null) 'Host': validWeb.host},
      webUri: validWeb,
      actionUri: validWeb,
    );
  }

  static ParsedScanPayload _parsePhone(String raw) {
    final cleaned = raw.replaceFirst(
      RegExp(r'^tel:', caseSensitive: false),
      '',
    );
    final normalized = cleaned.trim();
    final telUri = normalized.isNotEmpty
        ? Uri(scheme: 'tel', path: normalized)
        : null;
    return ParsedScanPayload(
      contentType: QrContentType.phone,
      rawValue: raw,
      isBarcode: false,
      fields: {if (normalized.isNotEmpty) 'Phone': normalized},
      phoneUri: telUri,
      actionUri: telUri,
    );
  }

  static ParsedScanPayload _parseEmail(String raw) {
    final uri = Uri.tryParse(raw);
    final email =
        uri?.path ??
        raw.replaceFirst(RegExp(r'^mailto:', caseSensitive: false), '');
    final subject = uri?.queryParameters['subject'] ?? '';
    final body = uri?.queryParameters['body'] ?? '';
    final mailUri = (uri != null && uri.scheme.toLowerCase() == 'mailto')
        ? uri
        : null;
    return ParsedScanPayload(
      contentType: QrContentType.email,
      rawValue: raw,
      isBarcode: false,
      fields: {
        if (email.isNotEmpty) 'Email': email,
        if (subject.isNotEmpty) 'Subject': subject,
        if (body.isNotEmpty) 'Body': body,
      },
      emailUri: mailUri,
      actionUri: mailUri,
    );
  }

  static ParsedScanPayload _parseSms(String raw) {
    String phone = '';
    String message = '';
    final upper = raw.toUpperCase();
    if (upper.startsWith('SMSTO:')) {
      final rest = raw.substring(6);
      final idx = rest.indexOf(':');
      if (idx >= 0) {
        phone = rest.substring(0, idx).trim();
        message = rest.substring(idx + 1).trim();
      } else {
        phone = rest.trim();
      }
    } else {
      final uri = Uri.tryParse(raw);
      phone = uri?.path.trim() ?? '';
      message = uri?.queryParameters['body']?.trim() ?? '';
    }
    final smsUri = phone.isNotEmpty
        ? Uri(
            scheme: 'smsto',
            path: phone,
            queryParameters: message.isNotEmpty ? {'body': message} : null,
          )
        : null;
    return ParsedScanPayload(
      contentType: QrContentType.sms,
      rawValue: raw,
      isBarcode: false,
      fields: {
        if (phone.isNotEmpty) 'Phone': phone,
        if (message.isNotEmpty) 'Message': message,
      },
      phoneUri: phone.isNotEmpty ? Uri(scheme: 'tel', path: phone) : null,
      smsUri: smsUri,
      actionUri: smsUri,
    );
  }

  static ParsedScanPayload _parseWifi(String raw) {
    final fields = <String, String>{};
    final body = raw.replaceFirst(RegExp(r'^WIFI:', caseSensitive: false), '');
    final parts = _splitEscaped(body, ';');
    for (final part in parts) {
      final idx = part.indexOf(':');
      if (idx <= 0) continue;
      final key = part.substring(0, idx).toUpperCase();
      final val = _unescapeWifi(part.substring(idx + 1));
      if (val.isEmpty) continue;
      switch (key) {
        case 'S':
          fields['SSID'] = val;
        case 'T':
          fields['Security'] = val;
        case 'P':
          fields['Password'] = val;
        case 'H':
          fields['Hidden'] = val.toLowerCase() == 'true' ? 'Yes' : 'No';
      }
    }
    return ParsedScanPayload(
      contentType: QrContentType.wifi,
      rawValue: raw,
      isBarcode: false,
      isSensitive: true,
      fields: fields,
    );
  }

  static ParsedScanPayload _parseVCard(String raw) {
    final fields = <String, String>{};
    String phone = '';
    String email = '';
    String website = '';
    final lines = raw.split(RegExp(r'\r?\n'));
    for (final line in lines) {
      final idx = line.indexOf(':');
      if (idx <= 0) continue;
      final keyPart = line.substring(0, idx).toUpperCase();
      final baseKey = keyPart.split(';').first;
      final val = _unescapeVCard(line.substring(idx + 1).trim());
      if (val.isEmpty) continue;
      switch (baseKey) {
        case 'FN':
          fields['Name'] = val;
        case 'ORG':
          fields['Organization'] = val;
        case 'TITLE':
          fields['Title'] = val;
        case 'TEL':
          phone = val;
          fields['Phone'] = val;
        case 'EMAIL':
          email = val;
          fields['Email'] = val;
        case 'URL':
          website = val;
          fields['Website'] = val;
        case 'ADR':
          final cleanedAdr = val
              .split(';')
              .map((s) => s.trim())
              .where((s) => s.isNotEmpty)
              .join(', ');
          if (cleanedAdr.isNotEmpty) fields['Address'] = cleanedAdr;
        case 'NOTE':
          fields['Note'] = val;
      }
    }

    final normalizedWeb = website.isEmpty
        ? null
        : Uri.tryParse(website.contains('://') ? website : 'https://$website');

    return ParsedScanPayload(
      contentType: QrContentType.vCard,
      rawValue: raw,
      isBarcode: false,
      fields: fields,
      phoneUri: phone.isNotEmpty ? Uri(scheme: 'tel', path: phone) : null,
      emailUri: email.isNotEmpty ? Uri(scheme: 'mailto', path: email) : null,
      webUri:
          (normalizedWeb != null &&
              (normalizedWeb.scheme == 'http' ||
                  normalizedWeb.scheme == 'https'))
          ? normalizedWeb
          : null,
    );
  }

  static ParsedScanPayload _parseUpi(String raw) {
    final uri = Uri.tryParse(raw);
    final params = uri?.queryParameters ?? const <String, String>{};
    final fields = <String, String>{
      if ((params['pa'] ?? '').isNotEmpty) 'UPI ID': params['pa']!,
      if ((params['pn'] ?? '').isNotEmpty) 'Payee': params['pn']!,
      if ((params['am'] ?? '').isNotEmpty)
        'Amount': '${params['cu'] ?? 'INR'} ${params['am']!}',
      if ((params['tn'] ?? '').isNotEmpty) 'Note': params['tn']!,
    };
    final validUpi = (uri != null && uri.scheme.toLowerCase() == 'upi')
        ? uri
        : null;
    return ParsedScanPayload(
      contentType: QrContentType.upiPayment,
      rawValue: raw,
      isBarcode: false,
      isSensitive: true,
      requiresVerificationWarning: true,
      fields: fields,
      upiUri: validUpi,
      actionUri: validUpi,
    );
  }

  static ParsedScanPayload _parseGeo(String raw) {
    final stripped = raw.replaceFirst(
      RegExp(r'^geo:', caseSensitive: false),
      '',
    );
    final parts = stripped.split('?');
    final coords = parts.first.split(',');
    final lat = coords.isNotEmpty ? coords[0].trim() : '';
    final lng = coords.length > 1 ? coords[1].trim() : '';
    final geoUri = Uri.tryParse(raw);
    final fallbackMap = (lat.isNotEmpty && lng.isNotEmpty)
        ? Uri.https('maps.google.com', '/', {'q': '$lat,$lng'})
        : null;
    return ParsedScanPayload(
      contentType: QrContentType.geoLocation,
      rawValue: raw,
      isBarcode: false,
      fields: {
        if (lat.isNotEmpty) 'Latitude': lat,
        if (lng.isNotEmpty) 'Longitude': lng,
      },
      mapUri: geoUri ?? fallbackMap,
      webUri: fallbackMap,
      actionUri: geoUri ?? fallbackMap,
    );
  }

  static ParsedScanPayload _parseCalendarEvent(String raw) {
    final fields = <String, String>{};
    final lines = raw.split(RegExp(r'\r?\n'));
    for (final line in lines) {
      final idx = line.indexOf(':');
      if (idx <= 0) continue;
      final key = line.substring(0, idx).split(';').first.toUpperCase();
      final val = _unescapeVCard(line.substring(idx + 1).trim());
      if (val.isEmpty) continue;
      switch (key) {
        case 'SUMMARY':
          fields['Event'] = val;
        case 'DTSTART':
          fields['Start'] = val;
        case 'DTEND':
          fields['End'] = val;
        case 'LOCATION':
          fields['Location'] = val;
        case 'DESCRIPTION':
          fields['Description'] = val;
      }
    }
    return ParsedScanPayload(
      contentType: QrContentType.calendarEvent,
      rawValue: raw,
      isBarcode: false,
      fields: fields,
    );
  }

  static List<String> _splitEscaped(String input, String delimiter) {
    final result = <String>[];
    final current = StringBuffer();
    var escaped = false;
    for (var i = 0; i < input.length; i++) {
      final ch = input[i];
      if (escaped) {
        current.write('\\');
        current.write(ch);
        escaped = false;
      } else if (ch == '\\') {
        escaped = true;
      } else if (ch == delimiter) {
        result.add(current.toString());
        current.clear();
      } else {
        current.write(ch);
      }
    }
    if (current.isNotEmpty) result.add(current.toString());
    return result;
  }

  static String _unescapeWifi(String value) {
    return value
        .replaceAll(r'\;', ';')
        .replaceAll(r'\,', ',')
        .replaceAll(r'\:', ':')
        .replaceAll(r'\"', '"')
        .replaceAll(r'\\', r'\');
  }

  static String _unescapeVCard(String value) {
    return value
        .replaceAll(r'\n', '\n')
        .replaceAll(r'\,', ',')
        .replaceAll(r'\;', ';')
        .replaceAll(r'\\', r'\');
  }
}

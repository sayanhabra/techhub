import 'dart:convert';

import 'package:techhub_app/features/qr_barcode/domain/entities/qr_content_entity.dart';
import 'package:techhub_app/features/qr_barcode/domain/enums/qr_barcode_error_code.dart';
import 'package:techhub_app/features/qr_barcode/domain/enums/qr_content_type.dart';
import 'package:techhub_app/features/qr_barcode/domain/repositories/qr_barcode_repository.dart';
import 'package:techhub_app/features/qr_barcode/utils/qr_barcode_validators.dart';
import 'package:techhub_app/features/tools/data/executors/upi_qr_executor.dart';
import 'package:techhub_app/features/tools/data/executors/wifi_qr_executor.dart';
import 'package:techhub_app/features/tools/domain/tool_capability.dart';
import 'package:techhub_app/features/tools/domain/tool_execution_result.dart';
import 'package:techhub_app/features/tools/domain/tool_input.dart';

/// Shared QR validation & encoding service covering all 12 [QrContentType]s.
///
/// Reuses existing [UpiQrExecutor] and [WifiQrExecutor] without duplicating
/// their proven validation/escaping rules.
class QrContentEncoderService {
  const QrContentEncoderService({
    this._upiExecutor = const UpiQrExecutor(),
    this._wifiExecutor = const WifiQrExecutor(),
  });

  /// Practical safe UTF-8 byte limit keeping generated QR codes scannable
  /// across mobile cameras (below QR Version 40-M raw max of 2,331 bytes).
  static const int maxPayloadBytes = 2000;

  final UpiQrExecutor _upiExecutor;
  final WifiQrExecutor _wifiExecutor;

  QrBarcodeException? validate(QrEncodeRequest request) {
    final f = request.fields;

    switch (request.type) {
      case QrContentType.plainText:
        if ((f['text'] ?? '').trim().isEmpty) {
          return const QrBarcodeException(
            code: QrBarcodeErrorCode.emptyInput,
            userMessage: 'Enter text to encode in the QR code.',
          );
        }
        return null;

      case QrContentType.websiteUrl:
      case QrContentType.socialProfile:
        final url = QrBarcodeValidators.parseNormalizedWebUrl(f['url'] ?? '');
        if (url == null) {
          return const QrBarcodeException(
            code: QrBarcodeErrorCode.invalidUrl,
            userMessage:
                'Enter a valid website URL (e.g., https://example.com).',
          );
        }
        return null;

      case QrContentType.wifi:
        final err = _wifiExecutor.validate(_buildWifiInput(f));
        if (err != null) {
          final message = switch (err) {
            ToolValidationCode.invalidWifiSsid =>
              'Enter a valid Wi-Fi network name (1–32 UTF-8 bytes).',
            ToolValidationCode.missingWifiPassword =>
              'Enter a password for secured Wi-Fi networks.',
            ToolValidationCode.weakWifiPassword =>
              'Wi-Fi password length is invalid for the selected security type.',
            _ => 'Enter a valid Wi-Fi network name and password.',
          };
          return QrBarcodeException(
            code: QrBarcodeErrorCode.invalidWifiCredentials,
            userMessage: message,
            technicalDetail: err.name,
          );
        }
        return null;

      case QrContentType.phone:
        if (!QrBarcodeValidators.isValidPhone(f['phone'] ?? '')) {
          return const QrBarcodeException(
            code: QrBarcodeErrorCode.invalidPhoneNumber,
            userMessage: 'Enter a valid phone number (5–15 digits).',
          );
        }
        return null;

      case QrContentType.email:
        if (!QrBarcodeValidators.isValidEmail(f['email'] ?? '')) {
          return const QrBarcodeException(
            code: QrBarcodeErrorCode.invalidEmailAddress,
            userMessage: 'Enter a valid email address.',
          );
        }
        return null;

      case QrContentType.sms:
        if (!QrBarcodeValidators.isValidPhone(f['phone'] ?? '')) {
          return const QrBarcodeException(
            code: QrBarcodeErrorCode.invalidPhoneNumber,
            userMessage: 'Enter a valid recipient phone number.',
          );
        }
        return null;

      case QrContentType.geoLocation:
        final lat = double.tryParse((f['latitude'] ?? '').trim());
        final lng = double.tryParse((f['longitude'] ?? '').trim());
        if (!QrBarcodeValidators.isValidLatitude(lat) ||
            !QrBarcodeValidators.isValidLongitude(lng)) {
          return const QrBarcodeException(
            code: QrBarcodeErrorCode.invalidCoordinates,
            userMessage:
                'Enter valid latitude (-90 to 90) and longitude (-180 to 180).',
          );
        }
        return null;

      case QrContentType.calendarEvent:
        final summary = (f['summary'] ?? '').trim();
        final start = DateTime.tryParse((f['start'] ?? '').trim());
        final end = DateTime.tryParse((f['end'] ?? '').trim());
        if (summary.isEmpty) {
          return const QrBarcodeException(
            code: QrBarcodeErrorCode.emptyInput,
            userMessage: 'Enter an event title.',
          );
        }
        if (start == null || end == null || !end.isAfter(start)) {
          return const QrBarcodeException(
            code: QrBarcodeErrorCode.invalidDateRange,
            userMessage: 'Event end time must be after the start time.',
          );
        }
        return null;

      case QrContentType.upiPayment:
        final err = _upiExecutor.validate(_buildUpiInput(f));
        if (err != null) {
          final message = switch (err) {
            ToolValidationCode.invalidUpiId =>
              'Enter a valid UPI ID (e.g., name@bank).',
            ToolValidationCode.invalidPayeeName =>
              'Enter a valid payee name (1–100 characters).',
            ToolValidationCode.invalidAmount =>
              'Enter a valid amount greater than 0 and up to 1,000,000.',
            ToolValidationCode.invalidTransactionNote =>
              'Transaction note must be 80 characters or fewer.',
            ToolValidationCode.invalidTransactionRef =>
              'Transaction reference contains invalid characters.',
            _ => 'Enter a valid UPI ID, payee name, and optional amount.',
          };
          return QrBarcodeException(
            code: QrBarcodeErrorCode.invalidUpiPayload,
            userMessage: message,
            technicalDetail: err.name,
          );
        }
        return null;

      case QrContentType.vCard:
      case QrContentType.businessInfo:
        final firstName = (f['firstName'] ?? '').trim();
        final lastName = (f['lastName'] ?? '').trim();
        final fullName = (f['fullName'] ?? '').trim();
        final org = (f['organization'] ?? '').trim();
        final hasIdentity = request.type == QrContentType.businessInfo
            ? org.isNotEmpty
            : (firstName.isNotEmpty ||
                  lastName.isNotEmpty ||
                  fullName.isNotEmpty ||
                  org.isNotEmpty);
        if (!hasIdentity) {
          return QrBarcodeException(
            code: QrBarcodeErrorCode.invalidContactInfo,
            userMessage: request.type == QrContentType.businessInfo
                ? 'Enter a business name.'
                : 'Enter at least a first name, last name, or organization.',
          );
        }
        final email = (f['email'] ?? '').trim();
        if (email.isNotEmpty && !QrBarcodeValidators.isValidEmail(email)) {
          return const QrBarcodeException(
            code: QrBarcodeErrorCode.invalidEmailAddress,
            userMessage: 'Enter a valid email address.',
          );
        }
        final phone = (f['phone'] ?? '').trim();
        if (phone.isNotEmpty && !QrBarcodeValidators.isValidPhone(phone)) {
          return const QrBarcodeException(
            code: QrBarcodeErrorCode.invalidPhoneNumber,
            userMessage: 'Enter a valid phone number.',
          );
        }
        final website = (f['website'] ?? '').trim();
        if (website.isNotEmpty &&
            QrBarcodeValidators.parseNormalizedWebUrl(website) == null) {
          return const QrBarcodeException(
            code: QrBarcodeErrorCode.invalidUrl,
            userMessage: 'Enter a valid website URL.',
          );
        }
        return null;
    }
  }

  Future<QrContentEntity> encode(QrEncodeRequest request) async {
    final validationError = validate(request);
    if (validationError != null) {
      throw validationError;
    }

    final f = request.fields;
    final now = DateTime.now().toUtc();
    final id = 'qr_${now.microsecondsSinceEpoch}';
    String encoded;
    String original;
    String defaultTitle;

    switch (request.type) {
      case QrContentType.plainText:
        original = (f['text'] ?? '').trim();
        encoded = original;
        defaultTitle = original.length > 32
            ? '${original.substring(0, 32)}…'
            : original;

      case QrContentType.websiteUrl:
      case QrContentType.socialProfile:
        final uri = QrBarcodeValidators.parseNormalizedWebUrl(f['url'] ?? '')!;
        original = (f['url'] ?? '').trim();
        encoded = uri.toString();
        defaultTitle = uri.host;

      case QrContentType.wifi:
        final result = await _wifiExecutor.execute(_buildWifiInput(f));
        if (result is! ToolExecutionSuccess<QrPayloadOutput>) {
          throw const QrBarcodeException(
            code: QrBarcodeErrorCode.invalidWifiCredentials,
            userMessage: 'Unable to encode Wi-Fi credentials.',
          );
        }
        original = (f['ssid'] ?? '').trim();
        encoded = result.output.payload;
        defaultTitle = result.output.title;

      case QrContentType.upiPayment:
        final result = await _upiExecutor.execute(_buildUpiInput(f));
        if (result is! ToolExecutionSuccess<QrPayloadOutput>) {
          throw const QrBarcodeException(
            code: QrBarcodeErrorCode.invalidUpiPayload,
            userMessage: 'Unable to encode UPI payment payload.',
          );
        }
        original = (f['upiId'] ?? '').trim();
        encoded = result.output.payload;
        defaultTitle = result.output.title;

      case QrContentType.phone:
        final normalized = QrBarcodeValidators.normalizePhone(f['phone'] ?? '');
        original = (f['phone'] ?? '').trim();
        encoded = 'tel:$normalized';
        defaultTitle = original;

      case QrContentType.email:
        final email = (f['email'] ?? '').trim();
        final subject = (f['subject'] ?? '').trim();
        final body = (f['body'] ?? '').trim();
        final params = <String, String>{
          if (subject.isNotEmpty) 'subject': subject,
          if (body.isNotEmpty) 'body': body,
        };
        original = email;
        encoded = Uri(
          scheme: 'mailto',
          path: email,
          queryParameters: params.isEmpty ? null : params,
        ).toString();
        defaultTitle = email;

      case QrContentType.sms:
        final phone = QrBarcodeValidators.normalizePhone(f['phone'] ?? '');
        final message = (f['message'] ?? '').trim();
        original = phone;
        encoded = message.isEmpty ? 'SMSTO:$phone' : 'SMSTO:$phone:$message';
        defaultTitle = 'SMS to $phone';

      case QrContentType.geoLocation:
        final lat = double.parse((f['latitude'] ?? '').trim());
        final lng = double.parse((f['longitude'] ?? '').trim());
        final label = (f['label'] ?? '').trim();
        original = '$lat,$lng';
        encoded = label.isEmpty
            ? 'geo:$lat,$lng'
            : 'geo:$lat,$lng?q=${Uri.encodeQueryComponent('$lat,$lng($label)')}';
        defaultTitle = label.isEmpty ? original : label;

      case QrContentType.calendarEvent:
        final summary = (f['summary'] ?? '').trim();
        final start = DateTime.parse((f['start'] ?? '').trim());
        final end = DateTime.parse((f['end'] ?? '').trim());
        final location = (f['location'] ?? '').trim();
        final description = (f['description'] ?? '').trim();
        final esc = QrBarcodeValidators.escapeVCardField;
        final lines = <String>[
          'BEGIN:VCALENDAR',
          'VERSION:2.0',
          'PRODID:-//TechHub+//QR Generator//EN',
          'BEGIN:VEVENT',
          'SUMMARY:${esc(summary)}',
          'DTSTART:${QrBarcodeValidators.formatIcalUtc(start)}',
          'DTEND:${QrBarcodeValidators.formatIcalUtc(end)}',
          if (location.isNotEmpty) 'LOCATION:${esc(location)}',
          if (description.isNotEmpty) 'DESCRIPTION:${esc(description)}',
          'END:VEVENT',
          'END:VCALENDAR',
        ];
        original = summary;
        encoded = lines.join('\r\n');
        defaultTitle = summary;

      case QrContentType.vCard:
      case QrContentType.businessInfo:
        final esc = QrBarcodeValidators.escapeVCardField;
        final firstName = (f['firstName'] ?? '').trim();
        final lastName = (f['lastName'] ?? '').trim();
        final fullName = (f['fullName'] ?? '').trim();
        final org = (f['organization'] ?? '').trim();
        final role = (f['title'] ?? '').trim();
        final phone = (f['phone'] ?? '').trim();
        final email = (f['email'] ?? '').trim();
        final website = (f['website'] ?? '').trim();
        final address = (f['address'] ?? '').trim();
        final note = (f['note'] ?? '').trim();

        final combinedName = [
          firstName,
          lastName,
        ].where((part) => part.isNotEmpty).join(' ');
        final displayName = request.type == QrContentType.businessInfo
            ? org
            : (fullName.isNotEmpty
                  ? fullName
                  : (combinedName.isNotEmpty ? combinedName : org));

        final nField = request.type == QrContentType.businessInfo
            ? 'N:;;;;'
            : 'N:${esc(lastName)};${esc(firstName)};;;';

        final lines = <String>[
          'BEGIN:VCARD',
          'VERSION:3.0',
          nField,
          'FN:${esc(displayName)}',
          if (org.isNotEmpty) 'ORG:${esc(org)}',
          if (role.isNotEmpty) 'TITLE:${esc(role)}',
          if (phone.isNotEmpty)
            'TEL:${QrBarcodeValidators.normalizePhone(phone)}',
          if (email.isNotEmpty) 'EMAIL:$email',
          if (website.isNotEmpty)
            'URL:${QrBarcodeValidators.parseNormalizedWebUrl(website)!}',
          if (address.isNotEmpty) 'ADR:;;${esc(address)};;;;',
          if (note.isNotEmpty) 'NOTE:${esc(note)}',
          'END:VCARD',
        ];
        original = displayName;
        encoded = lines.join('\r\n');
        defaultTitle = displayName;
    }

    final encodedByteLength = utf8.encode(encoded).length;
    if (encodedByteLength > maxPayloadBytes) {
      throw QrBarcodeException(
        code: QrBarcodeErrorCode.payloadTooLarge,
        userMessage:
            'QR content exceeds the safe capacity of $maxPayloadBytes bytes ($encodedByteLength bytes). Shorten the input.',
      );
    }

    // Never persist raw Wi-Fi passwords or UPI payment values in metadata maps.
    final safeMetadata =
        (request.type == QrContentType.wifi ||
            request.type == QrContentType.upiPayment)
        ? const <String, String>{}
        : <String, String>{
            for (final entry in f.entries)
              if (entry.key != 'password' && entry.value.trim().isNotEmpty)
                entry.key: entry.value.trim(),
          };

    return QrContentEntity(
      id: id,
      type: request.type,
      title: (request.title?.trim().isNotEmpty ?? false)
          ? request.title!.trim()
          : defaultTitle,
      originalContent: original,
      encodedContent: encoded,
      createdAt: now,
      metadata: safeMetadata,
    );
  }

  WifiQrInput _buildWifiInput(Map<String, String> f) {
    final sec = (f['security'] ?? 'wpa').trim().toLowerCase();
    final securityType = switch (sec) {
      'wep' => WifiSecurityType.wep,
      'open' || 'nopass' => WifiSecurityType.open,
      _ => WifiSecurityType.wpa,
    };
    return WifiQrInput(
      ssid: f['ssid'] ?? '',
      password: f['password'] ?? '',
      security: securityType,
      isHidden: (f['hidden'] ?? '').toLowerCase() == 'true',
    );
  }

  UpiQrInput _buildUpiInput(Map<String, String> f) {
    final amtRaw = (f['amount'] ?? '').trim();
    final amt = amtRaw.isEmpty ? null : double.tryParse(amtRaw);
    return UpiQrInput(
      payeeUpiId: f['upiId'] ?? '',
      payeeName: f['payeeName'] ?? '',
      amount: amtRaw.isNotEmpty && amt == null ? -1 : amt,
      note: f['note'],
      transactionRef: f['transactionRef'],
    );
  }
}

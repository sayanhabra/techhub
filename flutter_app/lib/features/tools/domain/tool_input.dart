import 'package:flutter/foundation.dart';

/// Base marker for strongly-typed local tool inputs.
@immutable
sealed class ToolInput {
  const ToolInput();
}

enum GstCalculationMode { exclusive, inclusive }

@immutable
class GstCalculatorInput extends ToolInput {
  const GstCalculatorInput({
    required this.amount,
    required this.ratePercent,
    required this.mode,
  });

  final double amount;
  final double ratePercent;
  final GstCalculationMode mode;
}

@immutable
class UpiQrInput extends ToolInput {
  const UpiQrInput({
    required this.payeeUpiId,
    required this.payeeName,
    this.amount,
    this.note,
  });

  final String payeeUpiId;
  final String payeeName;
  final double? amount;
  final String? note;
}

enum WifiSecurityType { wpa, wep, open }

@immutable
class WifiQrInput extends ToolInput {
  const WifiQrInput({
    required this.ssid,
    required this.password,
    required this.security,
    this.isHidden = false,
  });

  final String ssid;
  final String password;
  final WifiSecurityType security;
  final bool isHidden;
}

enum DigitalNoteAction {
  list,
  save,
  togglePin,
  delete,
  resolveKeepLocal,
  resolveUseServer,
}

@immutable
class DigitalNotesInput extends ToolInput {
  const DigitalNotesInput({
    required this.action,
    this.id,
    this.title = '',
    this.content = '',
    this.isPinned,
    this.query = '',
  });

  final DigitalNoteAction action;
  final String? id;
  final String title;
  final String content;
  final bool? isPinned;
  final String query;
}

@immutable
class ImageCompressInput extends ToolInput {
  const ImageCompressInput({
    required this.filePath,
    required this.fileName,
    this.quality = 75,
    this.maxWidth = 1920,
  });

  final String filePath;
  final String fileName;
  final int quality;
  final int? maxWidth;
}

import 'package:flutter/foundation.dart';
import 'package:techhub_app/features/notes/domain/note_metadata.dart';

/// Base marker for strongly-typed local tool inputs.
@immutable
sealed class ToolInput {
  const ToolInput();
}

enum GstCalculationMode { exclusive, inclusive, reverse }

enum GstSupplyType { intraState, interState }

enum GstRoundingMode { halfUp, ceil, floor, nearestRupee }

@immutable
class GstCalculatorInput extends ToolInput {
  const GstCalculatorInput({
    required this.amount,
    required this.ratePercent,
    required this.mode,
    this.amountText,
    this.rateText,
    this.supplyType = GstSupplyType.intraState,
    this.roundingMode = GstRoundingMode.halfUp,
    this.decimalPlaces = 2,
  });

  final double amount;
  final double ratePercent;
  final GstCalculationMode mode;
  final String? amountText;
  final String? rateText;
  final GstSupplyType supplyType;
  final GstRoundingMode roundingMode;
  final int decimalPlaces;
}

@immutable
class UpiQrInput extends ToolInput {
  const UpiQrInput({
    required this.payeeUpiId,
    required this.payeeName,
    this.amount,
    this.note,
    this.transactionRef,
  });

  final String payeeUpiId;
  final String payeeName;
  final double? amount;
  final String? note;
  final String? transactionRef;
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
  toggleFavorite,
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
    this.isFavorite,
    this.category,
    this.tags,
    this.query = '',
    this.sortOrder = NoteSortOrder.updatedDesc,
    this.filterMode = NoteFilterMode.all,
    this.categoryFilter,
    this.tagFilter,
  });

  final DigitalNoteAction action;
  final String? id;
  final String title;
  final String content;
  final bool? isPinned;
  final bool? isFavorite;
  final String? category;
  final List<String>? tags;
  final String query;
  final NoteSortOrder sortOrder;
  final NoteFilterMode filterMode;
  final String? categoryFilter;
  final String? tagFilter;
}

enum ImageCompressionPreset { lowSize, balanced, highQuality, custom }

enum ImageOutputFormat { keepOriginal, jpg, png, webp }

enum ImageResizeMode { original, maxWidth, percentage, customDimensions }

@immutable
class ImageCompressInput extends ToolInput {
  const ImageCompressInput({
    required this.filePath,
    required this.fileName,
    this.quality = 75,
    this.maxWidth = 1920,
    this.preset = ImageCompressionPreset.custom,
    this.outputFormat = ImageOutputFormat.keepOriginal,
    this.resizeMode,
    this.scalePercent = 100,
    this.targetWidth,
    this.targetHeight,
    this.maintainAspectRatio = true,
    this.targetSizeKb,
    this.stripMetadata = true,
  });

  final String filePath;
  final String fileName;
  final int quality;
  final int? maxWidth;
  final ImageCompressionPreset preset;
  final ImageOutputFormat outputFormat;
  final ImageResizeMode? resizeMode;
  final int scalePercent;
  final int? targetWidth;
  final int? targetHeight;
  final bool maintainAspectRatio;
  final int? targetSizeKb;
  final bool stripMetadata;
}

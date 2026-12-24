import 'package:flutter/foundation.dart';
import 'package:techhub_app/features/qr_barcode/domain/enums/barcode_format.dart';
import 'package:techhub_app/features/qr_barcode/domain/enums/qr_content_type.dart';

/// Origin of a stored QR or barcode history item.
enum QrBarcodeHistoryKind {
  generated,
  scanned;

  static QrBarcodeHistoryKind fromName(String? raw) {
    return raw == 'scanned'
        ? QrBarcodeHistoryKind.scanned
        : QrBarcodeHistoryKind.generated;
  }
}

/// Lightweight, metadata-only history item shared across generated and scanned
/// QR codes and 1D barcodes.
///
/// Full-resolution images and camera file paths are intentionally excluded to
/// keep storage small and privacy-safe.
@immutable
class QrBarcodeHistoryItem {
  const QrBarcodeHistoryItem({
    required this.id,
    required this.itemKind,
    required this.isBarcode,
    required this.contentType,
    required this.content,
    required this.createdAt,
    this.barcodeFormat,
    this.detectedFormatLabel,
    this.title,
    this.isFavorite = false,
  });

  final String id;
  final QrBarcodeHistoryKind itemKind;
  final bool isBarcode;
  final QrContentType contentType;
  final String content;
  final BarcodeFormatType? barcodeFormat;
  final String? detectedFormatLabel;
  final DateTime createdAt;
  final String? title;
  final bool isFavorite;

  /// Sensitive payloads are never persisted automatically without explicit user consent.
  bool get isSensitive =>
      contentType == QrContentType.wifi ||
      contentType == QrContentType.upiPayment;

  String get displayFormat => isBarcode
      ? (barcodeFormat?.label ?? detectedFormatLabel ?? 'Barcode')
      : 'QR Code';

  String get displayTitle {
    final t = title?.trim();
    if (t != null && t.isNotEmpty) return t;
    if (isSensitive) {
      return contentType == QrContentType.wifi ? 'Wi-Fi QR' : 'UPI Payment QR';
    }
    final firstLine = content.trim().split('\n').first;
    return firstLine.length > 48
        ? '${firstLine.substring(0, 48)}…'
        : firstLine;
  }

  QrBarcodeHistoryItem copyWith({
    String? id,
    QrBarcodeHistoryKind? itemKind,
    bool? isBarcode,
    QrContentType? contentType,
    String? content,
    BarcodeFormatType? barcodeFormat,
    String? detectedFormatLabel,
    DateTime? createdAt,
    String? title,
    bool? isFavorite,
  }) {
    return QrBarcodeHistoryItem(
      id: id ?? this.id,
      itemKind: itemKind ?? this.itemKind,
      isBarcode: isBarcode ?? this.isBarcode,
      contentType: contentType ?? this.contentType,
      content: content ?? this.content,
      barcodeFormat: barcodeFormat ?? this.barcodeFormat,
      detectedFormatLabel: detectedFormatLabel ?? this.detectedFormatLabel,
      createdAt: createdAt ?? this.createdAt,
      title: title ?? this.title,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'item_kind': itemKind.name,
    'is_barcode': isBarcode,
    'content_type': contentType.name,
    'content': content,
    if (barcodeFormat != null) 'barcode_format': barcodeFormat!.name,
    if (detectedFormatLabel != null)
      'detected_format_label': detectedFormatLabel,
    'created_at': createdAt.toUtc().toIso8601String(),
    if (title != null && title!.trim().isNotEmpty) 'title': title!.trim(),
    'is_favorite': isFavorite,
  };

  factory QrBarcodeHistoryItem.fromJson(Map<String, dynamic> json) {
    return QrBarcodeHistoryItem(
      id: json['id'] as String? ?? '',
      itemKind: QrBarcodeHistoryKind.fromName(json['item_kind'] as String?),
      isBarcode: json['is_barcode'] as bool? ?? false,
      contentType: QrContentType.fromName(json['content_type'] as String?),
      content: json['content'] as String? ?? '',
      barcodeFormat: BarcodeFormatType.fromName(
        json['barcode_format'] as String?,
      ),
      detectedFormatLabel: json['detected_format_label'] as String?,
      createdAt:
          DateTime.tryParse(json['created_at'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
      title: json['title'] as String?,
      isFavorite: json['is_favorite'] as bool? ?? false,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is QrBarcodeHistoryItem &&
            other.id == id &&
            other.itemKind == itemKind &&
            other.isBarcode == isBarcode &&
            other.contentType == contentType &&
            other.content == content &&
            other.barcodeFormat == barcodeFormat &&
            other.detectedFormatLabel == detectedFormatLabel &&
            other.createdAt == createdAt &&
            other.title == title &&
            other.isFavorite == isFavorite);
  }

  @override
  int get hashCode => Object.hash(
    id,
    itemKind,
    isBarcode,
    contentType,
    content,
    barcodeFormat,
    detectedFormatLabel,
    createdAt,
    title,
    isFavorite,
  );
}

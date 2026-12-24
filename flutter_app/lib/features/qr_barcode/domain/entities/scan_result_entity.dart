import 'package:flutter/foundation.dart';
import 'package:techhub_app/features/qr_barcode/domain/enums/qr_content_type.dart';

/// Immutable domain model representing a scanned QR code or barcode result.
@immutable
class ScanResultEntity {
  const ScanResultEntity({
    required this.id,
    required this.rawValue,
    required this.detectedFormat,
    required this.detectedContentType,
    required this.scannedAt,
    this.sourceImagePath,
    this.isFavorite = false,
  });

  final String id;
  final String rawValue;

  /// Human-readable detected symbology name (e.g., `QR Code`, `EAN-13`, `Code 128`).
  final String detectedFormat;

  final QrContentType detectedContentType;
  final DateTime scannedAt;
  final String? sourceImagePath;
  final bool isFavorite;

  ScanResultEntity copyWith({
    String? id,
    String? rawValue,
    String? detectedFormat,
    QrContentType? detectedContentType,
    DateTime? scannedAt,
    String? sourceImagePath,
    bool clearSourceImagePath = false,
    bool? isFavorite,
  }) {
    return ScanResultEntity(
      id: id ?? this.id,
      rawValue: rawValue ?? this.rawValue,
      detectedFormat: detectedFormat ?? this.detectedFormat,
      detectedContentType: detectedContentType ?? this.detectedContentType,
      scannedAt: scannedAt ?? this.scannedAt,
      sourceImagePath: clearSourceImagePath
          ? null
          : (sourceImagePath ?? this.sourceImagePath),
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'raw_value': rawValue,
    'detected_format': detectedFormat,
    'detected_content_type': detectedContentType.name,
    'scanned_at': scannedAt.toUtc().toIso8601String(),
    if (sourceImagePath != null) 'source_image_path': sourceImagePath,
    'is_favorite': isFavorite,
  };

  factory ScanResultEntity.fromJson(Map<String, dynamic> json) {
    return ScanResultEntity(
      id: json['id'] as String? ?? '',
      rawValue: json['raw_value'] as String? ?? '',
      detectedFormat: json['detected_format'] as String? ?? 'Unknown',
      detectedContentType: QrContentType.fromName(
        json['detected_content_type'] as String?,
      ),
      scannedAt:
          DateTime.tryParse(json['scanned_at'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
      sourceImagePath: json['source_image_path'] as String?,
      isFavorite: json['is_favorite'] as bool? ?? false,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is ScanResultEntity &&
            other.id == id &&
            other.rawValue == rawValue &&
            other.detectedFormat == detectedFormat &&
            other.detectedContentType == detectedContentType &&
            other.scannedAt == scannedAt &&
            other.sourceImagePath == sourceImagePath &&
            other.isFavorite == isFavorite);
  }

  @override
  int get hashCode => Object.hash(
    id,
    rawValue,
    detectedFormat,
    detectedContentType,
    scannedAt,
    sourceImagePath,
    isFavorite,
  );
}

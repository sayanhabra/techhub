import 'package:flutter/foundation.dart';
import 'package:techhub_app/features/qr_barcode/domain/enums/barcode_format.dart';

/// Immutable domain model representing a validated 1D barcode entry.
@immutable
class BarcodeContentEntity {
  const BarcodeContentEntity({
    required this.id,
    required this.format,
    required this.value,
    required this.title,
    required this.createdAt,
    this.metadata = const {},
  });

  final String id;
  final BarcodeFormatType format;
  final String value;
  final String title;
  final DateTime createdAt;
  final Map<String, String> metadata;

  BarcodeContentEntity copyWith({
    String? id,
    BarcodeFormatType? format,
    String? value,
    String? title,
    DateTime? createdAt,
    Map<String, String>? metadata,
  }) {
    return BarcodeContentEntity(
      id: id ?? this.id,
      format: format ?? this.format,
      value: value ?? this.value,
      title: title ?? this.title,
      createdAt: createdAt ?? this.createdAt,
      metadata: metadata ?? this.metadata,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'format': format.name,
    'value': value,
    'title': title,
    'created_at': createdAt.toUtc().toIso8601String(),
    'metadata': metadata,
  };

  factory BarcodeContentEntity.fromJson(Map<String, dynamic> json) {
    final rawMeta = json['metadata'];
    return BarcodeContentEntity(
      id: json['id'] as String? ?? '',
      format:
          BarcodeFormatType.fromName(json['format'] as String?) ??
          BarcodeFormatType.code128,
      value: json['value'] as String? ?? '',
      title: json['title'] as String? ?? '',
      createdAt:
          DateTime.tryParse(json['created_at'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
      metadata: rawMeta is Map
          ? rawMeta.map((k, v) => MapEntry(k.toString(), v.toString()))
          : const {},
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is BarcodeContentEntity &&
            other.id == id &&
            other.format == format &&
            other.value == value &&
            other.title == title &&
            other.createdAt == createdAt &&
            mapEquals(other.metadata, metadata));
  }

  @override
  int get hashCode => Object.hash(
    id,
    format,
    value,
    title,
    createdAt,
    Object.hashAllUnordered(
      metadata.entries.map((e) => Object.hash(e.key, e.value)),
    ),
  );
}

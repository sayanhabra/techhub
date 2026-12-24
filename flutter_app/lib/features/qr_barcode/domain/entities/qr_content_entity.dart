import 'package:flutter/foundation.dart';
import 'package:techhub_app/features/qr_barcode/domain/enums/qr_content_type.dart';

/// Immutable domain model representing a generated or saved QR code payload.
@immutable
class QrContentEntity {
  const QrContentEntity({
    required this.id,
    required this.type,
    required this.title,
    required this.originalContent,
    required this.encodedContent,
    required this.createdAt,
    this.metadata = const {},
  });

  final String id;
  final QrContentType type;
  final String title;
  final String originalContent;
  final String encodedContent;
  final DateTime createdAt;
  final Map<String, String> metadata;

  QrContentEntity copyWith({
    String? id,
    QrContentType? type,
    String? title,
    String? originalContent,
    String? encodedContent,
    DateTime? createdAt,
    Map<String, String>? metadata,
  }) {
    return QrContentEntity(
      id: id ?? this.id,
      type: type ?? this.type,
      title: title ?? this.title,
      originalContent: originalContent ?? this.originalContent,
      encodedContent: encodedContent ?? this.encodedContent,
      createdAt: createdAt ?? this.createdAt,
      metadata: metadata ?? this.metadata,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'type': type.name,
    'title': title,
    'original_content': originalContent,
    'encoded_content': encodedContent,
    'created_at': createdAt.toUtc().toIso8601String(),
    'metadata': metadata,
  };

  factory QrContentEntity.fromJson(Map<String, dynamic> json) {
    final rawMeta = json['metadata'];
    return QrContentEntity(
      id: json['id'] as String? ?? '',
      type: QrContentType.fromName(json['type'] as String?),
      title: json['title'] as String? ?? '',
      originalContent: json['original_content'] as String? ?? '',
      encodedContent: json['encoded_content'] as String? ?? '',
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
        (other is QrContentEntity &&
            other.id == id &&
            other.type == type &&
            other.title == title &&
            other.originalContent == originalContent &&
            other.encodedContent == encodedContent &&
            other.createdAt == createdAt &&
            mapEquals(other.metadata, metadata));
  }

  @override
  int get hashCode => Object.hash(
    id,
    type,
    title,
    originalContent,
    encodedContent,
    createdAt,
    Object.hashAllUnordered(
      metadata.entries.map((e) => Object.hash(e.key, e.value)),
    ),
  );
}

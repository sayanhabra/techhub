import 'package:flutter/foundation.dart';

/// Result categories tracked by AI Vision Studio history.
enum VisionResultType {
  analysis,
  caption,
  ocr,
  translation,
  productDescription,
  receipt,
  generatedImage,
  editedImage,
}

/// Lifecycle state for a Vision Studio history record.
enum VisionHistoryStatus { completed, failed, pending }

/// Privacy and retention policy class per data category.
enum VisionRetentionClass {
  textOnly,
  generatedImage,
  editedImage,
  originalUpload,
  sensitiveOcr,
}

/// Defines default local retention windows without keeping raw uploads.
@immutable
class VisionRetentionPolicy {
  const VisionRetentionPolicy({
    required this.retentionClass,
    required this.maxAge,
    required this.persistByDefault,
    required this.stripRawUploads,
  });

  final VisionRetentionClass retentionClass;
  final Duration maxAge;
  final bool persistByDefault;
  final bool stripRawUploads;

  static const textOnly = VisionRetentionPolicy(
    retentionClass: VisionRetentionClass.textOnly,
    maxAge: Duration(days: 90),
    persistByDefault: true,
    stripRawUploads: true,
  );

  static const generatedImage = VisionRetentionPolicy(
    retentionClass: VisionRetentionClass.generatedImage,
    maxAge: Duration(days: 30),
    persistByDefault: true,
    stripRawUploads: true,
  );

  static const editedImage = VisionRetentionPolicy(
    retentionClass: VisionRetentionClass.editedImage,
    maxAge: Duration(days: 30),
    persistByDefault: true,
    stripRawUploads: true,
  );

  /// Original uploaded images are never persisted in history by default.
  static const originalUpload = VisionRetentionPolicy(
    retentionClass: VisionRetentionClass.originalUpload,
    maxAge: Duration.zero,
    persistByDefault: false,
    stripRawUploads: true,
  );

  /// Sensitive OCR extractions have a shortened local retention window.
  static const sensitiveOcr = VisionRetentionPolicy(
    retentionClass: VisionRetentionClass.sensitiveOcr,
    maxAge: Duration(days: 7),
    persistByDefault: false,
    stripRawUploads: true,
  );

  static VisionRetentionPolicy forResultType(VisionResultType type) {
    switch (type) {
      case VisionResultType.ocr:
      case VisionResultType.receipt:
        return sensitiveOcr;
      case VisionResultType.generatedImage:
        return generatedImage;
      case VisionResultType.editedImage:
        return editedImage;
      case VisionResultType.analysis:
      case VisionResultType.caption:
      case VisionResultType.translation:
      case VisionResultType.productDescription:
        return textOnly;
    }
  }
}

/// Provider-independent history record for AI Vision Studio.
///
/// Raw uploaded images are never stored by default. Analytics and metadata
/// must contain only non-sensitive, provider-independent fields.
@immutable
class VisionHistoryItem {
  const VisionHistoryItem({
    required this.id,
    required this.toolId,
    required this.title,
    required this.createdAt,
    required this.resultType,
    required this.status,
    required this.ownerUserId,
    this.isFavorite = false,
    this.thumbnailPath,
    this.resultRef,
    this.textPreview,
    this.errorMessage,
    this.metadata = const {},
  });

  final String id;
  final String toolId;
  final String title;
  final DateTime createdAt;
  final VisionResultType resultType;
  final VisionHistoryStatus status;
  final String ownerUserId;
  final bool isFavorite;

  /// Optional local cached thumbnail path (never raw uploaded image by default).
  final String? thumbnailPath;

  /// Optional output file path (PNG/JPEG) or opaque result reference ID.
  final String? resultRef;

  /// Optional extracted/generated text preview (UTF-8, preserves Bengali/Hindi).
  final String? textPreview;

  /// Safe, user-facing failure reason for retryable failed records.
  final String? errorMessage;

  /// Provider-independent metadata (language, ratio, dimensions, etc.).
  final Map<String, String> metadata;

  VisionRetentionPolicy get retentionPolicy =>
      VisionRetentionPolicy.forResultType(resultType);

  bool isExpired(DateTime now) {
    final policy = retentionPolicy;
    if (policy.maxAge == Duration.zero) return true;
    return now.toUtc().difference(createdAt.toUtc()) > policy.maxAge;
  }

  bool get hasImageOutput =>
      (resultType == VisionResultType.generatedImage ||
          resultType == VisionResultType.editedImage) &&
      resultRef != null &&
      resultRef!.isNotEmpty;

  VisionHistoryItem copyWith({
    bool? isFavorite,
    VisionHistoryStatus? status,
    String? thumbnailPath,
    bool clearThumbnail = false,
    String? resultRef,
    bool clearResultRef = false,
    String? textPreview,
    String? errorMessage,
    Map<String, String>? metadata,
  }) {
    return VisionHistoryItem(
      id: id,
      toolId: toolId,
      title: title,
      createdAt: createdAt,
      resultType: resultType,
      status: status ?? this.status,
      ownerUserId: ownerUserId,
      isFavorite: isFavorite ?? this.isFavorite,
      thumbnailPath: clearThumbnail
          ? null
          : (thumbnailPath ?? this.thumbnailPath),
      resultRef: clearResultRef ? null : (resultRef ?? this.resultRef),
      textPreview: textPreview ?? this.textPreview,
      errorMessage: errorMessage ?? this.errorMessage,
      metadata: metadata ?? this.metadata,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'toolId': toolId,
    'title': title,
    'createdAt': createdAt.toUtc().toIso8601String(),
    'resultType': resultType.name,
    'status': status.name,
    'ownerUserId': ownerUserId,
    'isFavorite': isFavorite,
    if (thumbnailPath != null) 'thumbnailPath': thumbnailPath,
    if (resultRef != null) 'resultRef': resultRef,
    if (textPreview != null) 'textPreview': textPreview,
    if (errorMessage != null) 'errorMessage': errorMessage,
    'metadata': sanitizeMetadata(metadata),
  };

  factory VisionHistoryItem.fromJson(Map<String, dynamic> json) {
    final rawMeta = json['metadata'];
    final safeMeta = <String, String>{};
    if (rawMeta is Map) {
      for (final entry in rawMeta.entries) {
        safeMeta[entry.key.toString()] = entry.value.toString();
      }
    }
    return VisionHistoryItem(
      id: json['id']?.toString() ?? '',
      toolId: json['toolId']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      createdAt:
          DateTime.tryParse(json['createdAt']?.toString() ?? '')?.toUtc() ??
          DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
      resultType: VisionResultType.values.firstWhere(
        (e) => e.name == json['resultType'],
        orElse: () => VisionResultType.analysis,
      ),
      status: VisionHistoryStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => VisionHistoryStatus.completed,
      ),
      ownerUserId: json['ownerUserId']?.toString() ?? 'guest',
      isFavorite: json['isFavorite'] == true,
      thumbnailPath: json['thumbnailPath']?.toString(),
      resultRef: json['resultRef']?.toString(),
      textPreview: json['textPreview']?.toString(),
      errorMessage: json['errorMessage']?.toString(),
      metadata: sanitizeMetadata(safeMeta),
    );
  }

  static final RegExp _blockedMetaKey = RegExp(
    r'(api.?key|secret|token|auth|password|base64|raw.?image|image.?bytes|prompt.?raw)',
    caseSensitive: false,
  );

  /// Strips sensitive provider credentials or raw image payload keys before
  /// persistence or analytics reporting.
  static Map<String, String> sanitizeMetadata(Map<String, String> input) {
    final out = <String, String>{};
    for (final entry in input.entries) {
      if (!_blockedMetaKey.hasMatch(entry.key)) {
        out[entry.key] = entry.value;
      }
    }
    return Map<String, String>.unmodifiable(out);
  }
}

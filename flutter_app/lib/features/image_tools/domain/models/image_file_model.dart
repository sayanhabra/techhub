import 'package:flutter/foundation.dart';
import 'package:techhub_app/features/image_tools/domain/enums/image_format.dart';
import 'package:techhub_app/features/image_tools/domain/models/image_metadata_model.dart';

/// Core representation of a selected or produced image file.
@immutable
class ImageFileModel {
  const ImageFileModel({
    required this.filePath,
    required this.fileName,
    required this.fileSizeBytes,
    required this.extension,
    required this.format,
    this.metadata,
  });

  final String filePath;
  final String fileName;
  final int fileSizeBytes;
  final String extension;
  final ImageFormat format;
  final ImageMetadataModel? metadata;

  String get path => filePath;

  bool get hasMetadata => metadata != null;

  bool get isAnimated => metadata?.isAnimated ?? false;

  ImageFileModel copyWith({
    String? filePath,
    String? fileName,
    int? fileSizeBytes,
    String? extension,
    ImageFormat? format,
    ImageMetadataModel? metadata,
    bool clearMetadata = false,
  }) {
    return ImageFileModel(
      filePath: filePath ?? this.filePath,
      fileName: fileName ?? this.fileName,
      fileSizeBytes: fileSizeBytes ?? this.fileSizeBytes,
      extension: extension ?? this.extension,
      format: format ?? this.format,
      metadata: clearMetadata ? null : (metadata ?? this.metadata),
    );
  }

  Map<String, dynamic> toJson() => {
    'file_path': filePath,
    'file_name': fileName,
    'file_size_bytes': fileSizeBytes,
    'extension': extension,
    'format': format.name,
    if (metadata != null) 'metadata': metadata!.toJson(),
  };

  factory ImageFileModel.fromJson(Map<String, dynamic> json) {
    final rawMeta = json['metadata'];
    return ImageFileModel(
      filePath: json['file_path'] as String? ?? '',
      fileName: json['file_name'] as String? ?? '',
      fileSizeBytes: (json['file_size_bytes'] as num?)?.toInt() ?? 0,
      extension: json['extension'] as String? ?? '',
      format: ImageFormat.fromName(json['format'] as String?),
      metadata: rawMeta is Map<String, dynamic>
          ? ImageMetadataModel.fromJson(rawMeta)
          : null,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is ImageFileModel &&
            other.filePath == filePath &&
            other.fileName == fileName &&
            other.fileSizeBytes == fileSizeBytes &&
            other.extension == extension &&
            other.format == format &&
            other.metadata == metadata);
  }

  @override
  int get hashCode => Object.hash(
    filePath,
    fileName,
    fileSizeBytes,
    extension,
    format,
    metadata,
  );

  @override
  String toString() =>
      'ImageFileModel($fileName, ${format.label}, $fileSizeBytes B)';
}

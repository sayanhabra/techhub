import 'package:flutter/foundation.dart';

/// Immutable representation of a validated user-selected image queued for PDF conversion.
@immutable
class SelectedImageModel {
  const SelectedImageModel({
    required this.id,
    required this.filePath,
    required this.fileName,
    required this.fileSizeBytes,
    required this.width,
    required this.height,
    required this.formatLabel,
  });

  /// Stable unique identifier used for reordering and list diffing.
  final String id;
  final String filePath;
  final String fileName;
  final int fileSizeBytes;
  final int width;
  final int height;
  final String formatLabel;

  bool get isLandscape => width > height;

  SelectedImageModel copyWith({
    String? id,
    String? filePath,
    String? fileName,
    int? fileSizeBytes,
    int? width,
    int? height,
    String? formatLabel,
  }) {
    return SelectedImageModel(
      id: id ?? this.id,
      filePath: filePath ?? this.filePath,
      fileName: fileName ?? this.fileName,
      fileSizeBytes: fileSizeBytes ?? this.fileSizeBytes,
      width: width ?? this.width,
      height: height ?? this.height,
      formatLabel: formatLabel ?? this.formatLabel,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SelectedImageModel &&
          id == other.id &&
          filePath == other.filePath &&
          fileName == other.fileName &&
          fileSizeBytes == other.fileSizeBytes &&
          width == other.width &&
          height == other.height &&
          formatLabel == other.formatLabel;

  @override
  int get hashCode => Object.hash(
    id,
    filePath,
    fileName,
    fileSizeBytes,
    width,
    height,
    formatLabel,
  );
}

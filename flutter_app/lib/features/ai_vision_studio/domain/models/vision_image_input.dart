import 'package:flutter/foundation.dart';

/// Feature-specific image preprocessing presets (never uses one aggressive profile).
enum VisionPreprocessPreset {
  /// Balanced for scene explanation, object detection, alt text, captions.
  analysis(maxDimension: 1280, jpegQuality: 80),

  /// High resolution & quality to keep small/Indic text crisp for OCR.
  ocr(maxDimension: 2048, jpegQuality: 92),

  /// High fidelity for photo studio & e-commerce enhancement inputs.
  studio(maxDimension: 2048, jpegQuality: 90);

  const VisionPreprocessPreset({
    required this.maxDimension,
    required this.jpegQuality,
  });

  final int maxDimension;
  final int jpegQuality;
}

/// Immutable representation of a preprocessed image ready for Vision Studio.
///
/// Always points to a temporary copy; the user's original file is never mutated.
@immutable
class VisionImageInput {
  const VisionImageInput({
    required this.processedPath,
    required this.originalPath,
    required this.fileName,
    required this.mimeType,
    required this.width,
    required this.height,
    required this.originalSizeBytes,
    required this.processedSizeBytes,
    required this.preset,
    this.isCameraCapture = false,
  });

  final String processedPath;
  final String originalPath;
  final String fileName;
  final String mimeType;
  final int width;
  final int height;
  final int originalSizeBytes;
  final int processedSizeBytes;
  final VisionPreprocessPreset preset;
  final bool isCameraCapture;

  String get dimensionsLabel => '$width × $height px';
}

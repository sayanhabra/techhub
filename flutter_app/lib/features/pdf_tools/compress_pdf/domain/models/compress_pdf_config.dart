import 'package:flutter/foundation.dart';
import 'package:techhub_app/features/pdf_tools/compress_pdf/domain/models/compression_preset.dart';

/// Immutable configuration for offline PDF compression.
@immutable
class CompressPdfConfig {
  const CompressPdfConfig({
    this.preset = CompressionPreset.medium,
    this.targetDpi = PdfCompressDpiPreset.dpi150,
    this.jpegQuality = PdfCompressJpegQuality.medium,
    this.colorMode = PdfCompressColorMode.preserveOriginal,
    this.preserveMetadata = true,
    this.outputFileName = '',
  });

  factory CompressPdfConfig.fromPreset(
    CompressionPreset preset, {
    PdfCompressColorMode colorMode = PdfCompressColorMode.preserveOriginal,
    bool preserveMetadata = true,
    String outputFileName = '',
  }) {
    return switch (preset) {
      CompressionPreset.low => CompressPdfConfig(
        preset: preset,
        targetDpi: PdfCompressDpiPreset.dpi300,
        jpegQuality: PdfCompressJpegQuality.high,
        colorMode: colorMode,
        preserveMetadata: preserveMetadata,
        outputFileName: outputFileName,
      ),
      CompressionPreset.medium => CompressPdfConfig(
        preset: preset,
        targetDpi: PdfCompressDpiPreset.dpi150,
        jpegQuality: PdfCompressJpegQuality.medium,
        colorMode: colorMode,
        preserveMetadata: preserveMetadata,
        outputFileName: outputFileName,
      ),
      CompressionPreset.high => CompressPdfConfig(
        preset: preset,
        targetDpi: PdfCompressDpiPreset.dpi96,
        jpegQuality: PdfCompressJpegQuality.low,
        colorMode: colorMode,
        preserveMetadata: preserveMetadata,
        outputFileName: outputFileName,
      ),
    };
  }

  final CompressionPreset preset;
  final PdfCompressDpiPreset targetDpi;
  final PdfCompressJpegQuality jpegQuality;
  final PdfCompressColorMode colorMode;
  final bool preserveMetadata;
  final String outputFileName;

  CompressPdfConfig copyWith({
    CompressionPreset? preset,
    PdfCompressDpiPreset? targetDpi,
    PdfCompressJpegQuality? jpegQuality,
    PdfCompressColorMode? colorMode,
    bool? preserveMetadata,
    String? outputFileName,
  }) {
    return CompressPdfConfig(
      preset: preset ?? this.preset,
      targetDpi: targetDpi ?? this.targetDpi,
      jpegQuality: jpegQuality ?? this.jpegQuality,
      colorMode: colorMode ?? this.colorMode,
      preserveMetadata: preserveMetadata ?? this.preserveMetadata,
      outputFileName: outputFileName ?? this.outputFileName,
    );
  }
}

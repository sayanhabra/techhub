import 'package:flutter/foundation.dart';

/// Page selection modes for PDF to Images conversion.
enum PdfToImagesPageMode { allPages, selectedPages, customRange }

/// Output raster image formats supported by the installed encoding pipeline.
enum PdfToImagesFormat { png, jpeg, webp }

/// Supported DPI presets for rendering PDF points (`1/72 inch`) into pixels.
enum PdfDpiPreset {
  dpi72(72, '72 DPI'),
  dpi96(96, '96 DPI'),
  dpi150(150, '150 DPI'),
  dpi200(200, '200 DPI'),
  dpi300(300, '300 DPI');

  const PdfDpiPreset(this.dpi, this.label);

  final int dpi;
  final String label;
}

/// Lossy compression quality presets applicable to JPEG and lossy WebP outputs.
enum PdfJpegQualityPreset {
  low(60, 'Low'),
  medium(80, 'Medium'),
  high(92, 'High');

  const PdfJpegQualityPreset(this.qualityValue, this.label);

  final int qualityValue;
  final String label;
}

/// Page background fill mode passed directly to PDFium (`0xffffffff` or `0x00000000`).
enum PdfPageBackgroundOption { white, transparent }

/// Immutable configuration for PDF-to-Images rendering and encoding.
@immutable
class PdfToImagesConfig {
  const PdfToImagesConfig({
    this.pageMode = PdfToImagesPageMode.allPages,
    this.customRangeInput = '',
    this.format = PdfToImagesFormat.png,
    this.dpiPreset = PdfDpiPreset.dpi150,
    this.qualityPreset = PdfJpegQualityPreset.high,
    this.background = PdfPageBackgroundOption.white,
  });

  final PdfToImagesPageMode pageMode;
  final String customRangeInput;
  final PdfToImagesFormat format;
  final PdfDpiPreset dpiPreset;
  final PdfJpegQualityPreset qualityPreset;
  final PdfPageBackgroundOption background;

  /// PNG and WebP preserve alpha transparency natively; JPEG composites on white.
  bool get supportsTransparency => format != PdfToImagesFormat.jpeg;

  /// Quality presets apply to lossy JPEG and WebP; PNG uses lossless deflate.
  bool get usesLossyQuality => format != PdfToImagesFormat.png;

  PdfPageBackgroundOption get effectiveBackground =>
      supportsTransparency ? background : PdfPageBackgroundOption.white;

  String get fileExtension => switch (format) {
    PdfToImagesFormat.png => 'png',
    PdfToImagesFormat.jpeg => 'jpg',
    PdfToImagesFormat.webp => 'webp',
  };

  String get formatLabel => switch (format) {
    PdfToImagesFormat.png => 'PNG',
    PdfToImagesFormat.jpeg => 'JPG',
    PdfToImagesFormat.webp => 'WEBP',
  };

  /// Computes expected rendered pixel dimensions from PDF point sizes (`72 pt = 1 in`).
  ({int width, int height}) expectedPixelSize(
    double pageWidthPt,
    double pageHeightPt,
  ) {
    final w = ((pageWidthPt * dpiPreset.dpi) / 72.0).round().clamp(1, 100000);
    final h = ((pageHeightPt * dpiPreset.dpi) / 72.0).round().clamp(1, 100000);
    return (width: w, height: h);
  }

  PdfToImagesConfig copyWith({
    PdfToImagesPageMode? pageMode,
    String? customRangeInput,
    PdfToImagesFormat? format,
    PdfDpiPreset? dpiPreset,
    PdfJpegQualityPreset? qualityPreset,
    PdfPageBackgroundOption? background,
  }) {
    return PdfToImagesConfig(
      pageMode: pageMode ?? this.pageMode,
      customRangeInput: customRangeInput ?? this.customRangeInput,
      format: format ?? this.format,
      dpiPreset: dpiPreset ?? this.dpiPreset,
      qualityPreset: qualityPreset ?? this.qualityPreset,
      background: background ?? this.background,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PdfToImagesConfig &&
          pageMode == other.pageMode &&
          customRangeInput == other.customRangeInput &&
          format == other.format &&
          dpiPreset == other.dpiPreset &&
          qualityPreset == other.qualityPreset &&
          background == other.background;

  @override
  int get hashCode => Object.hash(
    pageMode,
    customRangeInput,
    format,
    dpiPreset,
    qualityPreset,
    background,
  );
}

/// Validation result for user-entered custom PDF page ranges (e.g., `1-3,5,8-10`).
@immutable
class PdfPageRangeParseResult {
  const PdfPageRangeParseResult({required this.pageNumbers, this.errorMessage});

  final List<int> pageNumbers;
  final String? errorMessage;

  bool get isValid => errorMessage == null && pageNumbers.isNotEmpty;
}

/// Validates and parses comma/hyphen page ranges while deduplicating and
/// preserving the user's intended page order.
abstract final class PdfPageRangeParser {
  static PdfPageRangeParseResult parse(String raw, int totalPages) {
    if (totalPages <= 0) {
      return const PdfPageRangeParseResult(
        pageNumbers: [],
        errorMessage: 'Document has no pages.',
      );
    }

    final trimmed = raw.trim();
    if (trimmed.isEmpty) {
      return PdfPageRangeParseResult(
        pageNumbers: const [],
        errorMessage:
            'Enter page numbers or ranges (e.g. 1-3, 5) up to $totalPages.',
      );
    }

    final seen = <int>{};
    final ordered = <int>[];
    final segments = trimmed.split(',');

    for (final rawSegment in segments) {
      final segment = rawSegment.trim();
      if (segment.isEmpty) {
        return const PdfPageRangeParseResult(
          pageNumbers: [],
          errorMessage: 'Remove trailing or empty commas from the page range.',
        );
      }

      if (segment.contains('-')) {
        final bounds = segment.split('-');
        if (bounds.length != 2) {
          return PdfPageRangeParseResult(
            pageNumbers: const [],
            errorMessage: 'Invalid range "$segment". Use start-end (e.g. 2-5).',
          );
        }
        final start = int.tryParse(bounds[0].trim());
        final end = int.tryParse(bounds[1].trim());
        if (start == null || end == null) {
          return PdfPageRangeParseResult(
            pageNumbers: const [],
            errorMessage: 'Invalid numbers in range "$segment".',
          );
        }
        if (start < 1 || end < 1 || start > end) {
          return PdfPageRangeParseResult(
            pageNumbers: const [],
            errorMessage:
                'Range "$segment" must go from a lower to higher page (≥ 1).',
          );
        }
        if (end > totalPages) {
          return PdfPageRangeParseResult(
            pageNumbers: const [],
            errorMessage:
                'Page $end exceeds the document total of $totalPages pages.',
          );
        }
        for (var p = start; p <= end; p++) {
          if (seen.add(p)) {
            ordered.add(p);
          }
        }
      } else {
        final page = int.tryParse(segment);
        if (page == null || page < 1) {
          return PdfPageRangeParseResult(
            pageNumbers: const [],
            errorMessage: 'Invalid page number "$segment".',
          );
        }
        if (page > totalPages) {
          return PdfPageRangeParseResult(
            pageNumbers: const [],
            errorMessage:
                'Page $page exceeds the document total of $totalPages pages.',
          );
        }
        if (seen.add(page)) {
          ordered.add(page);
        }
      }
    }

    if (ordered.isEmpty) {
      return const PdfPageRangeParseResult(
        pageNumbers: [],
        errorMessage: 'Select at least one valid page number.',
      );
    }

    return PdfPageRangeParseResult(
      pageNumbers: List<int>.unmodifiable(ordered),
    );
  }
}

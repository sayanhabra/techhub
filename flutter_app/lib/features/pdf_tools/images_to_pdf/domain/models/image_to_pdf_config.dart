import 'package:flutter/foundation.dart';

/// Supported PDF page dimensions.
enum PdfPageSizeOption { a4, a3, letter, legal, original }

/// Supported PDF page orientation strategies.
enum PdfPageOrientationOption { auto, portrait, landscape }

/// Supported image-to-page scaling/fitting behaviors (without unwanted stretching).
enum PdfImageFitOption { fitInside, fillPage, originalAspect }

/// Supported page margin presets.
enum PdfMarginOption { none, small, medium, custom }

/// Quality vs PDF size preset balancing JPEG/PNG resolution and compression.
enum PdfImageQualityOption { low, medium, high }

/// Immutable configuration for generating a PDF document from selected images.
@immutable
class ImageToPdfConfig {
  const ImageToPdfConfig({
    this.pageSize = PdfPageSizeOption.a4,
    this.orientation = PdfPageOrientationOption.auto,
    this.fitMode = PdfImageFitOption.fitInside,
    this.marginOption = PdfMarginOption.small,
    this.customMarginPt = 24,
    this.quality = PdfImageQualityOption.medium,
    this.outputFileName = '',
  });

  final PdfPageSizeOption pageSize;
  final PdfPageOrientationOption orientation;
  final PdfImageFitOption fitMode;
  final PdfMarginOption marginOption;
  final double customMarginPt;
  final PdfImageQualityOption quality;
  final String outputFileName;

  double get effectiveMarginPt {
    return switch (marginOption) {
      PdfMarginOption.none => 0,
      PdfMarginOption.small => 18,
      PdfMarginOption.medium => 36,
      PdfMarginOption.custom => customMarginPt.clamp(0, 72),
    };
  }

  ImageToPdfConfig copyWith({
    PdfPageSizeOption? pageSize,
    PdfPageOrientationOption? orientation,
    PdfImageFitOption? fitMode,
    PdfMarginOption? marginOption,
    double? customMarginPt,
    PdfImageQualityOption? quality,
    String? outputFileName,
  }) {
    return ImageToPdfConfig(
      pageSize: pageSize ?? this.pageSize,
      orientation: orientation ?? this.orientation,
      fitMode: fitMode ?? this.fitMode,
      marginOption: marginOption ?? this.marginOption,
      customMarginPt: customMarginPt ?? this.customMarginPt,
      quality: quality ?? this.quality,
      outputFileName: outputFileName ?? this.outputFileName,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ImageToPdfConfig &&
          pageSize == other.pageSize &&
          orientation == other.orientation &&
          fitMode == other.fitMode &&
          marginOption == other.marginOption &&
          customMarginPt == other.customMarginPt &&
          quality == other.quality &&
          outputFileName == other.outputFileName;

  @override
  int get hashCode => Object.hash(
    pageSize,
    orientation,
    fitMode,
    marginOption,
    customMarginPt,
    quality,
    outputFileName,
  );
}

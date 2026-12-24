import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:techhub_app/features/qr_barcode/domain/enums/qr_customization_enums.dart';

/// Curated free high-contrast color preset for QR codes.
@immutable
class QrColorPalettePreset {
  const QrColorPalettePreset({
    required this.id,
    required this.label,
    required this.foregroundColor,
    required this.backgroundColor,
    this.eyeColor,
  });

  final String id;
  final String label;
  final Color foregroundColor;
  final Color backgroundColor;
  final Color? eyeColor;

  static const List<QrColorPalettePreset> presets = [
    QrColorPalettePreset(
      id: 'classic',
      label: 'Classic',
      foregroundColor: Color(0xFF000000),
      backgroundColor: Color(0xFFFFFFFF),
    ),
    QrColorPalettePreset(
      id: 'royal_indigo',
      label: 'Indigo',
      foregroundColor: Color(0xFF1E3A8A),
      backgroundColor: Color(0xFFFFFFFF),
      eyeColor: Color(0xFF0F172A),
    ),
    QrColorPalettePreset(
      id: 'emerald',
      label: 'Emerald',
      foregroundColor: Color(0xFF065F46),
      backgroundColor: Color(0xFFFFFFFF),
      eyeColor: Color(0xFF064E3B),
    ),
    QrColorPalettePreset(
      id: 'crimson',
      label: 'Crimson',
      foregroundColor: Color(0xFF991B1B),
      backgroundColor: Color(0xFFFFFFFF),
      eyeColor: Color(0xFF450A0A),
    ),
    QrColorPalettePreset(
      id: 'espresso',
      label: 'Espresso',
      foregroundColor: Color(0xFF431407),
      backgroundColor: Color(0xFFFFFBEB),
    ),
    QrColorPalettePreset(
      id: 'teal_slate',
      label: 'Teal',
      foregroundColor: Color(0xFF115E59),
      backgroundColor: Color(0xFFF0FDFA),
      eyeColor: Color(0xFF0F172A),
    ),
    QrColorPalettePreset(
      id: 'inverted',
      label: 'Dark',
      foregroundColor: Color(0xFFF8FAFC),
      backgroundColor: Color(0xFF0F172A),
    ),
  ];
}

/// Immutable QR visual styling and export configuration.
@immutable
class QrCustomizationEntity {
  const QrCustomizationEntity({
    this.foregroundColor = const Color(0xFF000000),
    this.backgroundColor = const Color(0xFFFFFFFF),
    this.eyeColor,
    this.logoPath,
    this.logoSizeRatio = 0.20,
    this.logoBackgroundPadding = true,
    this.errorCorrectionLevel = QrErrorCorrectionOption.medium,
    this.patternStyle = QrPatternStyle.square,
    this.eyeShape = QrEyeShapeStyle.square,
    this.outputDimensionPx = 512,
    this.marginPx = 24,
    this.transparentBackground = false,
    this.exportFormat = QrExportFormat.png,
  });

  static const int minOutputDimensionPx = 128;
  static const int maxOutputDimensionPx = 2048;
  static const int minMarginPx = 0;
  static const int maxMarginPx = 96;
  static const double minLogoSizeRatio = 0.12;
  static const double maxLogoSizeRatio = 0.26;

  final Color foregroundColor;
  final Color backgroundColor;
  final Color? eyeColor;
  final String? logoPath;
  final double logoSizeRatio;
  final bool logoBackgroundPadding;
  final QrErrorCorrectionOption errorCorrectionLevel;
  final QrPatternStyle patternStyle;
  final QrEyeShapeStyle eyeShape;
  final int outputDimensionPx;
  final int marginPx;
  final bool transparentBackground;
  final QrExportFormat exportFormat;

  bool get hasLogo => logoPath != null && logoPath!.trim().isNotEmpty;

  Color get effectiveEyeColor => eyeColor ?? foregroundColor;

  /// Effective transparency applies only when the chosen export format supports alpha.
  bool get effectiveTransparentBackground =>
      transparentBackground && exportFormat.supportsTransparency;

  /// When a center logo is applied, higher error correction improves scan reliability.
  QrErrorCorrectionOption get effectiveErrorCorrection =>
      (hasLogo &&
          errorCorrectionLevel.index < QrErrorCorrectionOption.quartile.index)
      ? QrErrorCorrectionOption.high
      : errorCorrectionLevel;

  /// Computes WCAG 2.1 contrast ratio between two opaque colors (1.0 to 21.0).
  static double computeContrastRatio(Color a, Color b) {
    final l1 = a.computeLuminance();
    final l2 = b.computeLuminance();
    final lighter = math.max(l1, l2);
    final darker = math.min(l1, l2);
    return (lighter + 0.05) / (darker + 0.05);
  }

  /// Effective solid reference background used for contrast estimation.
  Color get contrastReferenceBackground =>
      effectiveTransparentBackground ? const Color(0xFFFFFFFF) : backgroundColor;

  double get moduleContrastRatio =>
      computeContrastRatio(foregroundColor, contrastReferenceBackground);

  double get eyeContrastRatio =>
      computeContrastRatio(effectiveEyeColor, contrastReferenceBackground);

  double get worstContrastRatio =>
      math.min(moduleContrastRatio, eyeContrastRatio);

  bool get hasLowContrast => worstContrastRatio < 3.0;

  bool get hasModerateContrast =>
      worstContrastRatio >= 3.0 && worstContrastRatio < 4.5;

  bool get isInvertedPalette =>
      foregroundColor.computeLuminance() >
      contrastReferenceBackground.computeLuminance();

  bool matchesPreset(QrColorPalettePreset preset) =>
      foregroundColor == preset.foregroundColor &&
      backgroundColor == preset.backgroundColor &&
      eyeColor == preset.eyeColor;

  QrCustomizationEntity copyWith({
    Color? foregroundColor,
    Color? backgroundColor,
    Color? eyeColor,
    bool clearEyeColor = false,
    String? logoPath,
    bool clearLogoPath = false,
    double? logoSizeRatio,
    bool? logoBackgroundPadding,
    QrErrorCorrectionOption? errorCorrectionLevel,
    QrPatternStyle? patternStyle,
    QrEyeShapeStyle? eyeShape,
    int? outputDimensionPx,
    int? marginPx,
    bool? transparentBackground,
    QrExportFormat? exportFormat,
  }) {
    return QrCustomizationEntity(
      foregroundColor: foregroundColor ?? this.foregroundColor,
      backgroundColor: backgroundColor ?? this.backgroundColor,
      eyeColor: clearEyeColor ? null : (eyeColor ?? this.eyeColor),
      logoPath: clearLogoPath ? null : (logoPath ?? this.logoPath),
      logoSizeRatio: (logoSizeRatio ?? this.logoSizeRatio).clamp(
        minLogoSizeRatio,
        maxLogoSizeRatio,
      ),
      logoBackgroundPadding:
          logoBackgroundPadding ?? this.logoBackgroundPadding,
      errorCorrectionLevel: errorCorrectionLevel ?? this.errorCorrectionLevel,
      patternStyle: patternStyle ?? this.patternStyle,
      eyeShape: eyeShape ?? this.eyeShape,
      outputDimensionPx: (outputDimensionPx ?? this.outputDimensionPx).clamp(
        minOutputDimensionPx,
        maxOutputDimensionPx,
      ),
      marginPx: (marginPx ?? this.marginPx).clamp(minMarginPx, maxMarginPx),
      transparentBackground:
          transparentBackground ?? this.transparentBackground,
      exportFormat: exportFormat ?? this.exportFormat,
    );
  }

  Map<String, dynamic> toJson() => {
    'foreground_color': foregroundColor.toARGB32(),
    'background_color': backgroundColor.toARGB32(),
    if (eyeColor != null) 'eye_color': eyeColor!.toARGB32(),
    if (logoPath != null) 'logo_path': logoPath,
    'logo_size_ratio': logoSizeRatio,
    'logo_background_padding': logoBackgroundPadding,
    'error_correction': errorCorrectionLevel.name,
    'pattern_style': patternStyle.name,
    'eye_shape': eyeShape.name,
    'output_dimension_px': outputDimensionPx,
    'margin_px': marginPx,
    'transparent_background': transparentBackground,
    'export_format': exportFormat.name,
  };

  factory QrCustomizationEntity.fromJson(Map<String, dynamic> json) {
    final fg = (json['foreground_color'] as num?)?.toInt();
    final bg = (json['background_color'] as num?)?.toInt();
    final eye = (json['eye_color'] as num?)?.toInt();
    return QrCustomizationEntity(
      foregroundColor: fg != null ? Color(fg) : const Color(0xFF000000),
      backgroundColor: bg != null ? Color(bg) : const Color(0xFFFFFFFF),
      eyeColor: eye != null ? Color(eye) : null,
      logoPath: json['logo_path'] as String?,
      logoSizeRatio:
          ((json['logo_size_ratio'] as num?)?.toDouble() ?? 0.20).clamp(
            minLogoSizeRatio,
            maxLogoSizeRatio,
          ),
      logoBackgroundPadding: json['logo_background_padding'] as bool? ?? true,
      errorCorrectionLevel: QrErrorCorrectionOption.fromName(
        json['error_correction'] as String?,
      ),
      patternStyle: QrPatternStyle.fromName(json['pattern_style'] as String?),
      eyeShape: QrEyeShapeStyle.fromName(json['eye_shape'] as String?),
      outputDimensionPx: (json['output_dimension_px'] as num?)?.toInt() ?? 512,
      marginPx: (json['margin_px'] as num?)?.toInt() ?? 24,
      transparentBackground: json['transparent_background'] as bool? ?? false,
      exportFormat: QrExportFormat.fromName(json['export_format'] as String?),
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is QrCustomizationEntity &&
            other.foregroundColor == foregroundColor &&
            other.backgroundColor == backgroundColor &&
            other.eyeColor == eyeColor &&
            other.logoPath == logoPath &&
            other.logoSizeRatio == logoSizeRatio &&
            other.logoBackgroundPadding == logoBackgroundPadding &&
            other.errorCorrectionLevel == errorCorrectionLevel &&
            other.patternStyle == patternStyle &&
            other.eyeShape == eyeShape &&
            other.outputDimensionPx == outputDimensionPx &&
            other.marginPx == marginPx &&
            other.transparentBackground == transparentBackground &&
            other.exportFormat == exportFormat);
  }

  @override
  int get hashCode => Object.hash(
    foregroundColor,
    backgroundColor,
    eyeColor,
    logoPath,
    logoSizeRatio,
    logoBackgroundPadding,
    errorCorrectionLevel,
    patternStyle,
    eyeShape,
    outputDimensionPx,
    marginPx,
    transparentBackground,
    exportFormat,
  );
}

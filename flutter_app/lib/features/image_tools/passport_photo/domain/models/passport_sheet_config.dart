import 'package:flutter/foundation.dart';
import 'package:techhub_app/features/image_tools/passport_photo/domain/models/passport_photo_preset.dart';

/// Supported printable sheet size presets.
enum PrintableSheetPreset {
  a4('A4', 210, 297, PhysicalUnit.millimeters),
  photo4x6('4 × 6 in', 4, 6, PhysicalUnit.inches),
  custom('Custom', 210, 297, PhysicalUnit.millimeters);

  const PrintableSheetPreset(this.label, this.width, this.height, this.unit);

  final String label;
  final double width;
  final double height;
  final PhysicalUnit unit;
}

/// Calculated non-overlapping placement layout for a printable photo sheet.
@immutable
class SheetGridLayout {
  const SheetGridLayout({
    required this.sheetWidthPx,
    required this.sheetHeightPx,
    required this.photoWidthPx,
    required this.photoHeightPx,
    required this.marginPx,
    required this.spacingPx,
    required this.columns,
    required this.rows,
    required this.placedCount,
  });

  final int sheetWidthPx;
  final int sheetHeightPx;
  final int photoWidthPx;
  final int photoHeightPx;
  final int marginPx;
  final int spacingPx;
  final int columns;
  final int rows;
  final int placedCount;

  int get maxCapacity => columns * rows;
  bool get isValid =>
      sheetWidthPx > 0 &&
      sheetHeightPx > 0 &&
      photoWidthPx > 0 &&
      photoHeightPx > 0 &&
      columns > 0 &&
      rows > 0 &&
      placedCount > 0;
}

@immutable
class PassportSheetConfig {
  const PassportSheetConfig({
    this.preset = PrintableSheetPreset.a4,
    this.customWidthMm = 210,
    this.customHeightMm = 297,
    this.marginMm = 5,
    this.spacingMm = 4,
    this.requestedCopies = 8,
    this.drawCutGuides = true,
  });

  static const int maxSheetTotalPixels = 60000000; // 60 MP safety limit

  final PrintableSheetPreset preset;
  final double customWidthMm;
  final double customHeightMm;
  final double marginMm;
  final double spacingMm;
  final int requestedCopies;
  final bool drawCutGuides;

  double get effectiveWidth =>
      preset == PrintableSheetPreset.custom ? customWidthMm : preset.width;

  double get effectiveHeight =>
      preset == PrintableSheetPreset.custom ? customHeightMm : preset.height;

  PhysicalUnit get effectiveUnit =>
      preset == PrintableSheetPreset.custom
          ? PhysicalUnit.millimeters
          : preset.unit;

  /// Computes guaranteed non-overlapping, in-bounds grid layout at [dpi].
  SheetGridLayout computeLayout({
    required int photoWidthPx,
    required int photoHeightPx,
    required int dpi,
  }) {
    final sheetPx = PassportPhotoPreset.calculatePixels(
      width: effectiveWidth,
      height: effectiveHeight,
      unit: effectiveUnit,
      dpi: dpi,
    );
    final marginPx = (marginMm * dpi / 25.4).round().clamp(0, 2000);
    final spacingPx = (spacingMm * dpi / 25.4).round().clamp(0, 2000);

    final usableW = sheetPx.widthPx - 2 * marginPx;
    final usableH = sheetPx.heightPx - 2 * marginPx;

    final cols = (photoWidthPx > 0 && usableW >= photoWidthPx)
        ? ((usableW + spacingPx) ~/ (photoWidthPx + spacingPx))
        : 0;
    final rows = (photoHeightPx > 0 && usableH >= photoHeightPx)
        ? ((usableH + spacingPx) ~/ (photoHeightPx + spacingPx))
        : 0;
    final maxCap = cols * rows;
    final placed = requestedCopies.clamp(0, maxCap);

    return SheetGridLayout(
      sheetWidthPx: sheetPx.widthPx,
      sheetHeightPx: sheetPx.heightPx,
      photoWidthPx: photoWidthPx,
      photoHeightPx: photoHeightPx,
      marginPx: marginPx,
      spacingPx: spacingPx,
      columns: cols,
      rows: rows,
      placedCount: placed,
    );
  }

  PassportSheetConfig copyWith({
    PrintableSheetPreset? preset,
    double? customWidthMm,
    double? customHeightMm,
    double? marginMm,
    double? spacingMm,
    int? requestedCopies,
    bool? drawCutGuides,
  }) {
    return PassportSheetConfig(
      preset: preset ?? this.preset,
      customWidthMm: customWidthMm ?? this.customWidthMm,
      customHeightMm: customHeightMm ?? this.customHeightMm,
      marginMm: (marginMm ?? this.marginMm).clamp(0, 50),
      spacingMm: (spacingMm ?? this.spacingMm).clamp(0, 40),
      requestedCopies: (requestedCopies ?? this.requestedCopies).clamp(1, 100),
      drawCutGuides: drawCutGuides ?? this.drawCutGuides,
    );
  }
}

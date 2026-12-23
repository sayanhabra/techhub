import 'package:flutter/foundation.dart';

/// Immutable representation of an individual page inside a PDF document.
@immutable
class PdfPageModel {
  const PdfPageModel({
    required this.pageIndex,
    required this.pageNumber,
    required this.width,
    required this.height,
    this.rotation = 0,
    this.isSelected = false,
  });

  /// Zero-based page index (`0 .. pageCount - 1`).
  final int pageIndex;

  /// One-based display page number (`1 .. pageCount`).
  final int pageNumber;

  /// Page width in PDF points (1/72 inch).
  final double width;

  /// Page height in PDF points (1/72 inch).
  final double height;

  /// Rotation angle in clockwise degrees (`0`, `90`, `180`, `270`).
  final int rotation;

  /// UI/operation selection state for Split, Reorder, Extract, Rotate, or Delete.
  final bool isSelected;

  PdfPageModel copyWith({
    int? pageIndex,
    int? pageNumber,
    double? width,
    double? height,
    int? rotation,
    bool? isSelected,
  }) {
    return PdfPageModel(
      pageIndex: pageIndex ?? this.pageIndex,
      pageNumber: pageNumber ?? this.pageNumber,
      width: width ?? this.width,
      height: height ?? this.height,
      rotation: rotation ?? this.rotation,
      isSelected: isSelected ?? this.isSelected,
    );
  }

  Map<String, dynamic> toJson() => {
    'page_index': pageIndex,
    'page_number': pageNumber,
    'width': width,
    'height': height,
    'rotation': rotation,
    'is_selected': isSelected,
  };

  factory PdfPageModel.fromJson(Map<String, dynamic> json) => PdfPageModel(
    pageIndex: (json['page_index'] as num?)?.toInt() ?? 0,
    pageNumber: (json['page_number'] as num?)?.toInt() ?? 1,
    width: (json['width'] as num?)?.toDouble() ?? 0,
    height: (json['height'] as num?)?.toDouble() ?? 0,
    rotation: (json['rotation'] as num?)?.toInt() ?? 0,
    isSelected: json['is_selected'] as bool? ?? false,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PdfPageModel &&
          pageIndex == other.pageIndex &&
          pageNumber == other.pageNumber &&
          width == other.width &&
          height == other.height &&
          rotation == other.rotation &&
          isSelected == other.isSelected;

  @override
  int get hashCode =>
      Object.hash(pageIndex, pageNumber, width, height, rotation, isSelected);
}

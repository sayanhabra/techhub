import 'package:flutter/foundation.dart';
import 'package:techhub_app/features/pdf_tools/core/models/pdf_page_model.dart';

/// Immutable UI/selection wrapper around a PDF page inside PDF to Images.
@immutable
class PdfPageSelectionModel {
  const PdfPageSelectionModel({required this.page, this.isSelected = true});

  final PdfPageModel page;
  final bool isSelected;

  int get pageNumber => page.pageNumber;
  int get pageIndex => page.pageIndex;

  PdfPageSelectionModel copyWith({PdfPageModel? page, bool? isSelected}) {
    return PdfPageSelectionModel(
      page: page ?? this.page,
      isSelected: isSelected ?? this.isSelected,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PdfPageSelectionModel &&
          page == other.page &&
          isSelected == other.isSelected;

  @override
  int get hashCode => Object.hash(page, isSelected);
}

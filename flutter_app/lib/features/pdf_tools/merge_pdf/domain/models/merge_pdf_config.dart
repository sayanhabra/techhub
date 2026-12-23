import 'package:flutter/foundation.dart';

/// Configuration options for Phase 10.4 Merge PDF.
///
/// Output page order strictly matches the ordered document list, keeping all
/// pages and their native sizes/vectors/fonts from each source PDF.
///
/// Note: `pdfrx` (`2.4.8`) creates a fresh `FPDF_CreateNewDocument` container
/// via `PdfDocument.createNew` and does not expose public `/Info` dictionary
/// setters or source outline merging, so custom Title/Author/Subject metadata
/// fields are intentionally omitted rather than promised silently.
@immutable
class MergePdfConfig {
  const MergePdfConfig({this.outputFileName = ''});

  final String outputFileName;

  MergePdfConfig copyWith({String? outputFileName}) {
    return MergePdfConfig(
      outputFileName: outputFileName ?? this.outputFileName,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MergePdfConfig && outputFileName == other.outputFileName;

  @override
  int get hashCode => outputFileName.hashCode;
}

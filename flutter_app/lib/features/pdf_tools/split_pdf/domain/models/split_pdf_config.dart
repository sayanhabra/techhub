import 'package:flutter/foundation.dart';
import 'package:techhub_app/features/pdf_tools/split_pdf/domain/models/split_pdf_mode.dart';
import 'package:techhub_app/features/pdf_tools/utils/pdf_file_utils.dart';
import 'package:techhub_app/features/pdf_tools/utils/pdf_page_range_utils.dart';

/// User-editable custom range row for `SplitPdfMode.customRanges`.
@immutable
class SplitPdfCustomRangeEntry {
  const SplitPdfCustomRangeEntry({required this.id, this.expression = ''});

  final String id;
  final String expression;

  SplitPdfCustomRangeEntry copyWith({String? id, String? expression}) {
    return SplitPdfCustomRangeEntry(
      id: id ?? this.id,
      expression: expression ?? this.expression,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SplitPdfCustomRangeEntry &&
          id == other.id &&
          expression == other.expression;

  @override
  int get hashCode => Object.hash(id, expression);
}

/// Resolved output PDF specification prior to execution.
@immutable
class SplitPdfOutputGroup {
  const SplitPdfOutputGroup({
    required this.partNumber,
    required this.pageNumbers,
    required this.suggestedFileName,
    required this.pageRangeLabel,
  });

  final int partNumber;
  final List<int> pageNumbers;
  final String suggestedFileName;
  final String pageRangeLabel;
}

/// Live plan evaluation summarizing groups, gaps, overlaps, and validation status.
@immutable
class SplitPdfPlan {
  const SplitPdfPlan({
    required this.groups,
    this.errorMessage,
    this.gapPages = const [],
    this.overlappingPages = const [],
  });

  final List<SplitPdfOutputGroup> groups;
  final String? errorMessage;
  final List<int> gapPages;
  final List<int> overlappingPages;

  bool get isValid => errorMessage == null && groups.isNotEmpty;
}

/// Immutable configuration for Phase 10.5 Split PDF operations.
@immutable
class SplitPdfConfig {
  const SplitPdfConfig({
    this.mode = SplitPdfMode.everyPage,
    this.customRanges = const [SplitPdfCustomRangeEntry(id: 'range_1')],
    this.fixedPagesPerFile = 2,
    this.selectedPageNumbers = const [],
    this.outputPrefix = '',
  });

  final SplitPdfMode mode;
  final List<SplitPdfCustomRangeEntry> customRanges;
  final int fixedPagesPerFile;
  final List<int> selectedPageNumbers;
  final String outputPrefix;

  SplitPdfConfig copyWith({
    SplitPdfMode? mode,
    List<SplitPdfCustomRangeEntry>? customRanges,
    int? fixedPagesPerFile,
    List<int>? selectedPageNumbers,
    String? outputPrefix,
  }) {
    return SplitPdfConfig(
      mode: mode ?? this.mode,
      customRanges: customRanges ?? this.customRanges,
      fixedPagesPerFile: fixedPagesPerFile ?? this.fixedPagesPerFile,
      selectedPageNumbers: selectedPageNumbers ?? this.selectedPageNumbers,
      outputPrefix: outputPrefix ?? this.outputPrefix,
    );
  }

  /// Derives concrete ordered [SplitPdfOutputGroup] targets and validation status.
  SplitPdfPlan buildPlan(int totalPages) {
    if (totalPages <= 0) {
      return const SplitPdfPlan(
        groups: [],
        errorMessage: 'Select a valid PDF document with at least 1 page.',
      );
    }

    final trimmedPrefix = outputPrefix.trim();
    final safePrefix = trimmedPrefix.isEmpty
        ? ''
        : '${PdfFileUtils.sanitizeBaseName(trimmedPrefix)}_';

    switch (mode) {
      case SplitPdfMode.everyPage:
        final groups = List<SplitPdfOutputGroup>.generate(totalPages, (index) {
          final pageNum = index + 1;
          final padded = pageNum.toString().padLeft(3, '0');
          return SplitPdfOutputGroup(
            partNumber: pageNum,
            pageNumbers: [pageNum],
            suggestedFileName: '${safePrefix}Page_$padded.pdf',
            pageRangeLabel: 'Page $pageNum',
          );
        }, growable: false);
        return SplitPdfPlan(groups: groups);

      case SplitPdfMode.customRanges:
        final eval = PdfPageRangeUtils.evaluateCustomGroups(
          customRanges.map((e) => e.expression).toList(growable: false),
          totalPages,
        );
        if (!eval.isValid) {
          return SplitPdfPlan(
            groups: const [],
            errorMessage: eval.errorMessage,
            gapPages: eval.gapPages,
            overlappingPages: eval.overlappingPages,
          );
        }
        final groups = <SplitPdfOutputGroup>[];
        for (var i = 0; i < eval.groupResults.length; i++) {
          final pages = eval.groupResults[i];
          final partNum = i + 1;
          final paddedPart = partNum.toString().padLeft(3, '0');
          final rangeTag = _filenameRangeTag(pages);
          groups.add(
            SplitPdfOutputGroup(
              partNumber: partNum,
              pageNumbers: pages,
              suggestedFileName:
                  '${safePrefix}Part_${paddedPart}_$rangeTag.pdf',
              pageRangeLabel:
                  'Pages ${PdfPageRangeUtils.formatPageSummary(pages)}',
            ),
          );
        }
        return SplitPdfPlan(
          groups: List<SplitPdfOutputGroup>.unmodifiable(groups),
          gapPages: eval.gapPages,
        );

      case SplitPdfMode.fixedPageCount:
        if (fixedPagesPerFile < 1) {
          return const SplitPdfPlan(
            groups: [],
            errorMessage: 'Pages per file must be at least 1.',
          );
        }
        if (fixedPagesPerFile > totalPages) {
          return SplitPdfPlan(
            groups: const [],
            errorMessage:
                'Pages per file ($fixedPagesPerFile) exceeds total pages ($totalPages).',
          );
        }
        final groups = <SplitPdfOutputGroup>[];
        var partNum = 1;
        for (var start = 1; start <= totalPages; start += fixedPagesPerFile) {
          final end = (start + fixedPagesPerFile - 1).clamp(1, totalPages);
          final pages = List<int>.generate(
            end - start + 1,
            (offset) => start + offset,
            growable: false,
          );
          final paddedPart = partNum.toString().padLeft(3, '0');
          final rangeTag = start == end ? 'p$start' : 'p$start-$end';
          groups.add(
            SplitPdfOutputGroup(
              partNumber: partNum,
              pageNumbers: pages,
              suggestedFileName:
                  '${safePrefix}Part_${paddedPart}_$rangeTag.pdf',
              pageRangeLabel: start == end
                  ? 'Page $start'
                  : 'Pages $start–$end',
            ),
          );
          partNum++;
        }
        return SplitPdfPlan(
          groups: List<SplitPdfOutputGroup>.unmodifiable(groups),
        );

      case SplitPdfMode.extractSelected:
        if (selectedPageNumbers.isEmpty) {
          return const SplitPdfPlan(
            groups: [],
            errorMessage: 'Select at least one page to extract.',
          );
        }
        final sortedUnique = <int>{};
        for (final p in selectedPageNumbers) {
          if (p >= 1 && p <= totalPages) {
            sortedUnique.add(p);
          }
        }
        final ordered = sortedUnique.toList()..sort();
        if (ordered.isEmpty) {
          return SplitPdfPlan(
            groups: const [],
            errorMessage: 'Select valid pages between 1 and $totalPages.',
          );
        }
        final rangeLabel = PdfPageRangeUtils.formatPageSummary(ordered);
        final fileTag = _filenameRangeTag(ordered);
        return SplitPdfPlan(
          groups: [
            SplitPdfOutputGroup(
              partNumber: 1,
              pageNumbers: List<int>.unmodifiable(ordered),
              suggestedFileName: '${safePrefix}Extracted_$fileTag.pdf',
              pageRangeLabel: 'Pages $rangeLabel',
            ),
          ],
        );
    }
  }

  static String _filenameRangeTag(List<int> pages) {
    if (pages.isEmpty) return 'pages';
    final formatted = PdfPageRangeUtils.formatPageSummary(
      pages,
    ).replaceAll('–', '-').replaceAll(', ', '_');
    if (formatted.length <= 24) {
      return 'p$formatted';
    }
    return 'p${pages.first}-p${pages.last}_${pages.length}pg';
  }
}

import 'package:flutter/foundation.dart';

/// Validated parse result for a single page-range expression (e.g. `1-5, 8`).
@immutable
class PdfSingleRangeParseResult {
  const PdfSingleRangeParseResult({
    required this.pageNumbers,
    this.errorMessage,
  });

  final List<int> pageNumbers;
  final String? errorMessage;

  bool get isValid => errorMessage == null && pageNumbers.isNotEmpty;
}

/// Validated evaluation across multiple split range groups.
@immutable
class PdfCustomSplitGroupsEvaluation {
  const PdfCustomSplitGroupsEvaluation({
    required this.groupResults,
    required this.overlappingPages,
    required this.gapPages,
    this.errorMessage,
  });

  final List<List<int>> groupResults;
  final List<int> overlappingPages;
  final List<int> gapPages;
  final String? errorMessage;

  bool get isValid =>
      errorMessage == null &&
      groupResults.isNotEmpty &&
      overlappingPages.isEmpty;
}

/// Strict pure-Dart page-range parser, validator, and formatter reusable
/// across Phase 10.5 Split PDF and subsequent page-level PDF tools.
abstract final class PdfPageRangeUtils {
  /// Parses a single range string like `1-5`, `1,3,5`, or `2-6,9,12-14`
  /// against `1..totalPages`.
  ///
  /// Preserves the user's specified page order and rejects empty expressions,
  /// non-numeric tokens, reversed ranges, out-of-bounds pages, and duplicate
  /// page numbers rather than silently ignoring them.
  static PdfSingleRangeParseResult parseStrict(String raw, int totalPages) {
    if (totalPages <= 0) {
      return const PdfSingleRangeParseResult(
        pageNumbers: [],
        errorMessage: 'Document has no pages.',
      );
    }

    final trimmed = raw.trim();
    if (trimmed.isEmpty) {
      return PdfSingleRangeParseResult(
        pageNumbers: const [],
        errorMessage:
            'Enter page numbers or ranges (e.g. 1-5 or 1,3,5) up to $totalPages.',
      );
    }

    final seen = <int>{};
    final ordered = <int>[];
    final segments = trimmed.split(',');

    for (final rawSegment in segments) {
      final segment = rawSegment.trim();
      if (segment.isEmpty) {
        return const PdfSingleRangeParseResult(
          pageNumbers: [],
          errorMessage: 'Remove empty or trailing commas in the page range.',
        );
      }

      if (segment.contains('-')) {
        final bounds = segment.split('-');
        if (bounds.length != 2) {
          return PdfSingleRangeParseResult(
            pageNumbers: const [],
            errorMessage: 'Invalid range "$segment". Use start-end (e.g. 1-5).',
          );
        }
        final start = int.tryParse(bounds[0].trim());
        final end = int.tryParse(bounds[1].trim());
        if (start == null || end == null) {
          return PdfSingleRangeParseResult(
            pageNumbers: const [],
            errorMessage: 'Non-numeric value in range "$segment".',
          );
        }
        if (start < 1 || end < 1) {
          return PdfSingleRangeParseResult(
            pageNumbers: const [],
            errorMessage: 'Page numbers in "$segment" must be at least 1.',
          );
        }
        if (start > end) {
          return PdfSingleRangeParseResult(
            pageNumbers: const [],
            errorMessage:
                'Reversed range "$segment" is invalid ($start > $end).',
          );
        }
        if (end > totalPages) {
          return PdfSingleRangeParseResult(
            pageNumbers: const [],
            errorMessage:
                'Page $end exceeds the document total of $totalPages pages.',
          );
        }
        for (var page = start; page <= end; page++) {
          if (!seen.add(page)) {
            return PdfSingleRangeParseResult(
              pageNumbers: const [],
              errorMessage: 'Duplicate page $page inside "$trimmed".',
            );
          }
          ordered.add(page);
        }
      } else {
        final page = int.tryParse(segment);
        if (page == null) {
          return PdfSingleRangeParseResult(
            pageNumbers: const [],
            errorMessage: 'Invalid page token "$segment".',
          );
        }
        if (page < 1) {
          return const PdfSingleRangeParseResult(
            pageNumbers: [],
            errorMessage: 'Page numbers must be at least 1.',
          );
        }
        if (page > totalPages) {
          return PdfSingleRangeParseResult(
            pageNumbers: const [],
            errorMessage:
                'Page $page exceeds the document total of $totalPages pages.',
          );
        }
        if (!seen.add(page)) {
          return PdfSingleRangeParseResult(
            pageNumbers: const [],
            errorMessage: 'Duplicate page $page inside "$trimmed".',
          );
        }
        ordered.add(page);
      }
    }

    if (ordered.isEmpty) {
      return const PdfSingleRangeParseResult(
        pageNumbers: [],
        errorMessage: 'Enter at least one valid page number.',
      );
    }

    return PdfSingleRangeParseResult(
      pageNumbers: List<int>.unmodifiable(ordered),
    );
  }

  /// Evaluates multiple user-defined custom split range groups, reporting
  /// per-group errors, cross-group overlaps, and omitted (gap) pages.
  static PdfCustomSplitGroupsEvaluation evaluateCustomGroups(
    List<String> expressions,
    int totalPages,
  ) {
    if (totalPages <= 0) {
      return const PdfCustomSplitGroupsEvaluation(
        groupResults: [],
        overlappingPages: [],
        gapPages: [],
        errorMessage: 'Document has no pages.',
      );
    }

    if (expressions.isEmpty) {
      return const PdfCustomSplitGroupsEvaluation(
        groupResults: [],
        overlappingPages: [],
        gapPages: [],
        errorMessage: 'Add at least one page range to split.',
      );
    }

    final groups = <List<int>>[];
    final usedPages = <int>{};
    final overlaps = <int>{};

    for (var i = 0; i < expressions.length; i++) {
      final res = parseStrict(expressions[i], totalPages);
      if (!res.isValid) {
        return PdfCustomSplitGroupsEvaluation(
          groupResults: const [],
          overlappingPages: const [],
          gapPages: const [],
          errorMessage: 'Range ${i + 1}: ${res.errorMessage}',
        );
      }
      for (final p in res.pageNumbers) {
        if (!usedPages.add(p)) {
          overlaps.add(p);
        }
      }
      groups.add(res.pageNumbers);
    }

    final sortedOverlaps = overlaps.toList()..sort();
    final gaps = <int>[];
    for (var p = 1; p <= totalPages; p++) {
      if (!usedPages.contains(p)) {
        gaps.add(p);
      }
    }

    final overlapError = sortedOverlaps.isNotEmpty
        ? 'Overlapping pages across ranges: ${formatPageSummary(sortedOverlaps)}. Remove duplicates so each page belongs to at most one split file.'
        : null;

    return PdfCustomSplitGroupsEvaluation(
      groupResults: List<List<int>>.unmodifiable(groups),
      overlappingPages: List<int>.unmodifiable(sortedOverlaps),
      gapPages: List<int>.unmodifiable(gaps),
      errorMessage: overlapError,
    );
  }

  /// Formats a list of 1-based page numbers compactly (e.g. `1–5, 8, 10–12`).
  static String formatPageSummary(List<int> pageNumbers) {
    if (pageNumbers.isEmpty) return '';
    if (pageNumbers.length == 1) return '${pageNumbers.first}';

    final parts = <String>[];
    var rangeStart = pageNumbers.first;
    var rangeEnd = pageNumbers.first;

    for (var i = 1; i < pageNumbers.length; i++) {
      final current = pageNumbers[i];
      if (current == rangeEnd + 1) {
        rangeEnd = current;
      } else {
        parts.add(
          rangeStart == rangeEnd ? '$rangeStart' : '$rangeStart–$rangeEnd',
        );
        rangeStart = current;
        rangeEnd = current;
      }
    }
    parts.add(rangeStart == rangeEnd ? '$rangeStart' : '$rangeStart–$rangeEnd');
    return parts.join(', ');
  }
}

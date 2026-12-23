import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/features/pdf_tools/pdf_to_images/presentation/widgets/pdf_page_thumbnail.dart';
import 'package:techhub_app/features/pdf_tools/utils/pdf_page_range_utils.dart';

/// Lazy thumbnail grid allowing users to pick exact pages to extract into one
/// combined PDF while preserving original-document page order.
class PdfSplitPageGrid extends StatelessWidget {
  const PdfSplitPageGrid({
    super.key,
    required this.totalPages,
    required this.selectedPageNumbers,
    required this.thumbnails,
    required this.loadingThumbnails,
    required this.isLocked,
    required this.onTogglePage,
    required this.onSelectAll,
    required this.onDeselectAll,
    required this.onRequestThumbnail,
  });

  final int totalPages;
  final List<int> selectedPageNumbers;
  final Map<int, Uint8List> thumbnails;
  final Set<int> loadingThumbnails;
  final bool isLocked;
  final ValueChanged<int> onTogglePage;
  final VoidCallback onSelectAll;
  final VoidCallback onDeselectAll;
  final ValueChanged<int> onRequestThumbnail;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final selectedSet = selectedPageNumbers.toSet();

    return TechHubCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Select Pages to Extract',
                  style: theme.textTheme.titleMedium,
                ),
              ),
              Text(
                '${selectedPageNumbers.length} / $totalPages',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            selectedPageNumbers.isEmpty
                ? 'Tap pages to include them in one extracted PDF.'
                : 'Selected: ${PdfPageRangeUtils.formatPageSummary(selectedPageNumbers)}',
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: AppSpacing.xs),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed: isLocked ? null : onSelectAll,
                child: const Text('Select All'),
              ),
              TextButton(
                onPressed: isLocked ? null : onDeselectAll,
                child: const Text('Deselect All'),
              ),
            ],
          ),
          SizedBox(
            height: totalPages <= 3 ? 170 : 320,
            child: GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                mainAxisSpacing: AppSpacing.xs,
                crossAxisSpacing: AppSpacing.xs,
                childAspectRatio: 0.72,
              ),
              itemCount: totalPages,
              itemBuilder: (context, index) {
                final pageNumber = index + 1;
                return PdfPageThumbnailTile(
                  pageNumber: pageNumber,
                  isSelected: selectedSet.contains(pageNumber),
                  isLoading: loadingThumbnails.contains(pageNumber),
                  thumbnailBytes: thumbnails[pageNumber],
                  onRequestThumbnail: () => onRequestThumbnail(pageNumber),
                  onTap: isLocked ? () {} : () => onTogglePage(pageNumber),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

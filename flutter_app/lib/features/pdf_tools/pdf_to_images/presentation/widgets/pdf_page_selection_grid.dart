import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/features/pdf_tools/pdf_to_images/domain/models/pdf_page_selection_model.dart';
import 'package:techhub_app/features/pdf_tools/pdf_to_images/domain/models/pdf_to_images_config.dart';
import 'package:techhub_app/features/pdf_tools/pdf_to_images/presentation/widgets/pdf_page_thumbnail.dart';

/// Page selection controller UI supporting All Pages, Selected Pages thumbnails
/// (with lazy viewport rendering), and Custom Page Ranges (`1-5, 8, 10-12`).
class PdfPageSelectionGrid extends StatefulWidget {
  const PdfPageSelectionGrid({
    super.key,
    required this.pages,
    required this.thumbnails,
    required this.loadingThumbnails,
    required this.config,
    required this.selectedCount,
    required this.rangeError,
    required this.isLocked,
    required this.onConfigChanged,
    required this.onTogglePage,
    required this.onSelectAll,
    required this.onDeselectAll,
    required this.onRequestThumbnail,
  });

  final List<PdfPageSelectionModel> pages;
  final Map<int, Uint8List> thumbnails;
  final Set<int> loadingThumbnails;
  final PdfToImagesConfig config;
  final int selectedCount;
  final String? rangeError;
  final bool isLocked;
  final ValueChanged<PdfToImagesConfig> onConfigChanged;
  final ValueChanged<int> onTogglePage;
  final VoidCallback onSelectAll;
  final VoidCallback onDeselectAll;
  final ValueChanged<int> onRequestThumbnail;

  @override
  State<PdfPageSelectionGrid> createState() => _PdfPageSelectionGridState();
}

class _PdfPageSelectionGridState extends State<PdfPageSelectionGrid> {
  late final TextEditingController _rangeController;

  @override
  void initState() {
    super.initState();
    _rangeController = TextEditingController(
      text: widget.config.customRangeInput,
    );
  }

  @override
  void didUpdateWidget(covariant PdfPageSelectionGrid oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.config.customRangeInput != _rangeController.text) {
      _rangeController.text = widget.config.customRangeInput;
    }
  }

  @override
  void dispose() {
    _rangeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final total = widget.pages.length;

    return TechHubCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Pages to Convert',
                  style: theme.textTheme.titleMedium,
                ),
              ),
              Text(
                '${widget.selectedCount} / $total selected',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              ChoiceChip(
                label: const Text('All Pages'),
                selected:
                    widget.config.pageMode == PdfToImagesPageMode.allPages,
                onSelected: widget.isLocked
                    ? null
                    : (_) => widget.onConfigChanged(
                        widget.config.copyWith(
                          pageMode: PdfToImagesPageMode.allPages,
                        ),
                      ),
              ),
              ChoiceChip(
                label: const Text('Select Pages'),
                selected:
                    widget.config.pageMode == PdfToImagesPageMode.selectedPages,
                onSelected: widget.isLocked
                    ? null
                    : (_) => widget.onConfigChanged(
                        widget.config.copyWith(
                          pageMode: PdfToImagesPageMode.selectedPages,
                        ),
                      ),
              ),
              ChoiceChip(
                label: const Text('Custom Range'),
                selected:
                    widget.config.pageMode == PdfToImagesPageMode.customRange,
                onSelected: widget.isLocked
                    ? null
                    : (_) => widget.onConfigChanged(
                        widget.config.copyWith(
                          pageMode: PdfToImagesPageMode.customRange,
                        ),
                      ),
              ),
            ],
          ),
          if (widget.config.pageMode == PdfToImagesPageMode.customRange) ...[
            const SizedBox(height: AppSpacing.md),
            TechHubTextField(
              controller: _rangeController,
              label: 'Page Range (1–$total)',
              hintText: 'e.g. 1-3, 5, 8-10',
              errorText: widget.rangeError,
              onChanged: widget.isLocked
                  ? null
                  : (val) => widget.onConfigChanged(
                      widget.config.copyWith(customRangeInput: val),
                    ),
            ),
          ],
          if (widget.pages.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: widget.isLocked ? null : widget.onSelectAll,
                  child: const Text('Select All'),
                ),
                TextButton(
                  onPressed: widget.isLocked ? null : widget.onDeselectAll,
                  child: const Text('Deselect All'),
                ),
              ],
            ),
            SizedBox(
              height: widget.pages.length <= 3 ? 170 : 320,
              child: GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  mainAxisSpacing: AppSpacing.xs,
                  crossAxisSpacing: AppSpacing.xs,
                  childAspectRatio: 0.72,
                ),
                itemCount: widget.pages.length,
                itemBuilder: (context, index) {
                  final item = widget.pages[index];
                  final isVisuallySelected = switch (widget.config.pageMode) {
                    PdfToImagesPageMode.allPages => true,
                    PdfToImagesPageMode.selectedPages => item.isSelected,
                    PdfToImagesPageMode.customRange => PdfPageRangeParser.parse(
                      widget.config.customRangeInput,
                      total,
                    ).pageNumbers.contains(item.pageNumber),
                  };

                  return PdfPageThumbnailTile(
                    pageNumber: item.pageNumber,
                    isSelected: isVisuallySelected,
                    isLoading: widget.loadingThumbnails.contains(
                      item.pageNumber,
                    ),
                    thumbnailBytes: widget.thumbnails[item.pageNumber],
                    onRequestThumbnail: () =>
                        widget.onRequestThumbnail(item.pageNumber),
                    onTap: widget.isLocked
                        ? () {}
                        : () => widget.onTogglePage(item.pageNumber),
                  );
                },
              ),
            ),
          ],
        ],
      ),
    );
  }
}

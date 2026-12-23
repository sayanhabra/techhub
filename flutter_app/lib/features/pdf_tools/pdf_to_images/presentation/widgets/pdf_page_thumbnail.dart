import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:techhub_app/core/constants/app_radii.dart';
import 'package:techhub_app/core/theme/app_colors.dart';

/// Individual PDF page tile displaying a lazy thumbnail, page number, and selection indicator.
class PdfPageThumbnailTile extends StatefulWidget {
  const PdfPageThumbnailTile({
    super.key,
    required this.pageNumber,
    required this.isSelected,
    required this.isLoading,
    required this.thumbnailBytes,
    required this.onRequestThumbnail,
    required this.onTap,
  });

  final int pageNumber;
  final bool isSelected;
  final bool isLoading;
  final Uint8List? thumbnailBytes;
  final VoidCallback onRequestThumbnail;
  final VoidCallback onTap;

  @override
  State<PdfPageThumbnailTile> createState() => _PdfPageThumbnailTileState();
}

class _PdfPageThumbnailTileState extends State<PdfPageThumbnailTile> {
  @override
  void initState() {
    super.initState();
    _scheduleRequest();
  }

  @override
  void didUpdateWidget(covariant PdfPageThumbnailTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.pageNumber != widget.pageNumber ||
        (oldWidget.thumbnailBytes != null && widget.thumbnailBytes == null)) {
      _scheduleRequest();
    }
  }

  void _scheduleRequest() {
    if (widget.thumbnailBytes == null && !widget.isLoading) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && widget.thumbnailBytes == null && !widget.isLoading) {
          widget.onRequestThumbnail();
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.techHubColors;

    return Semantics(
      selected: widget.isSelected,
      button: true,
      label: 'Page ${widget.pageNumber}',
      child: InkWell(
        onTap: widget.onTap,
        borderRadius: AppRadii.input,
        child: Container(
          decoration: BoxDecoration(
            color: colors.surfaceVariant,
            borderRadius: AppRadii.input,
            border: Border.all(
              color: widget.isSelected
                  ? theme.colorScheme.primary
                  : theme.colorScheme.outline.withValues(alpha: 0.25),
              width: widget.isSelected ? 2.2 : 1,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (widget.thumbnailBytes != null)
                Image.memory(
                  widget.thumbnailBytes!,
                  fit: BoxFit.contain,
                  gaplessPlayback: true,
                )
              else
                Center(
                  child: widget.isLoading
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(
                          '${widget.pageNumber}',
                          style: theme.textTheme.titleMedium,
                        ),
                ),
              Positioned(
                left: 6,
                bottom: 6,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.68),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    'Page ${widget.pageNumber}',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              Positioned(
                right: 6,
                top: 6,
                child: Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    color: widget.isSelected
                        ? theme.colorScheme.primary
                        : Colors.black.withValues(alpha: 0.35),
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 1.5),
                  ),
                  child: widget.isSelected
                      ? const Icon(
                          Icons.check_rounded,
                          size: 14,
                          color: Colors.white,
                        )
                      : null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

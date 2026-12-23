import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/theme/app_colors.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/features/pdf_tools/pdf_to_images/domain/models/converted_image_model.dart';
import 'package:techhub_app/features/pdf_tools/pdf_to_images/providers/pdf_to_images_provider.dart';
import 'package:techhub_app/features/pdf_tools/utils/pdf_size_utils.dart';
import 'package:techhub_app/features/tools/data/image_export_service.dart';
import 'package:techhub_app/techhub_icons/app_icons.dart';
import 'package:techhub_app/techhub_icons/techhub_icon.dart';

/// Full-screen interactive viewer for inspecting converted page images on demand.
class PdfToImagesPreviewScreen extends ConsumerStatefulWidget {
  const PdfToImagesPreviewScreen({
    super.key,
    required this.images,
    this.initialIndex = 0,
  });

  final List<ConvertedImageModel> images;
  final int initialIndex;

  @override
  ConsumerState<PdfToImagesPreviewScreen> createState() =>
      _PdfToImagesPreviewScreenState();
}

class _PdfToImagesPreviewScreenState
    extends ConsumerState<PdfToImagesPreviewScreen> {
  late final PageController _pageController;
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    final maxIdx = widget.images.isEmpty ? 0 : widget.images.length - 1;
    _currentIndex = widget.initialIndex.clamp(0, maxIdx);
    _pageController = PageController(initialPage: _currentIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _handleSave(ConvertedImageModel image) async {
    final result = await ref
        .read(pdfToImagesControllerProvider.notifier)
        .saveImageToGallery(image);
    if (!mounted || result == null) return;
    final messenger = ScaffoldMessenger.of(context)..hideCurrentSnackBar();
    switch (result) {
      case ImageSaveSuccess():
        messenger.showSnackBar(
          SnackBar(content: Text('Saved ${image.outputFileName} to Gallery.')),
        );
      case ImageSaveFailure(:final type):
        final message = switch (type) {
          ImageSaveErrorType.missingFile => 'Converted image file is missing.',
          ImageSaveErrorType.permissionDenied =>
            'Permission denied while saving to Gallery.',
          ImageSaveErrorType.notEnoughSpace =>
            'Not enough storage space to save image.',
          ImageSaveErrorType.unsupportedFormat =>
            'Image format is not supported by Gallery export.',
          ImageSaveErrorType.saveFailed =>
            'Unable to save image to Gallery right now.',
        };
        messenger.showSnackBar(SnackBar(content: Text(message)));
    }
  }

  Future<void> _handleShare(ConvertedImageModel image) async {
    final outcome = await ref
        .read(pdfToImagesControllerProvider.notifier)
        .shareImages([image], subjectText: image.outputFileName);
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context)..hideCurrentSnackBar();
    if (outcome == PdfToImagesShareOutcome.cancelled) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Sharing cancelled.')),
      );
    } else if (outcome == PdfToImagesShareOutcome.failed) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Unable to share this image right now.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.techHubColors;
    final isExporting = ref.watch(
      pdfToImagesControllerProvider.select((s) => s.isExporting),
    );

    if (widget.images.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Image Preview')),
        body: const SafeArea(
          child: Center(
            child: TechHubEmptyState(
              icon: Icons.broken_image_outlined,
              svgIcon: AppIcons.error,
              title: 'Image unavailable',
              subtitle: 'No converted image was found to display.',
            ),
          ),
        ),
      );
    }

    final current = widget.images[_currentIndex];

    return Scaffold(
      appBar: AppBar(
        title: Text(
          current.outputFileName,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          IconButton(
            tooltip: 'Save to Gallery',
            onPressed: isExporting ? null : () => _handleSave(current),
            icon: const TechHubIcon(AppIcons.download, size: 20),
          ),
          IconButton(
            tooltip: 'Share Image',
            onPressed: isExporting ? null : () => _handleShare(current),
            icon: const TechHubIcon(AppIcons.share, size: 20),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: widget.images.length,
                onPageChanged: (index) {
                  setState(() => _currentIndex = index);
                },
                itemBuilder: (context, index) {
                  final item = widget.images[index];
                  final file = File(item.outputFilePath);
                  if (!file.existsSync()) {
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.all(AppSpacing.screenHorizontal),
                        child: TechHubEmptyState(
                          icon: Icons.broken_image_outlined,
                          svgIcon: AppIcons.error,
                          title: 'Image file missing',
                          subtitle:
                              'This converted image could not be read from app storage.',
                        ),
                      ),
                    );
                  }

                  return InteractiveViewer(
                    minScale: 0.75,
                    maxScale: 4.0,
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        child: Image.file(
                          file,
                          fit: BoxFit.contain,
                          errorBuilder: (_, _, _) => const TechHubEmptyState(
                            icon: Icons.broken_image_outlined,
                            svgIcon: AppIcons.error,
                            title: 'Unable to display image',
                            subtitle:
                                'The image file could not be decoded on screen.',
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm,
              ),
              decoration: BoxDecoration(
                color: colors.surfaceVariant,
                border: Border(top: BorderSide(color: colors.border)),
              ),
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.xs,
                children: [
                  Text(
                    'Page ${current.pageNumber} (${_currentIndex + 1}/${widget.images.length})',
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    '${current.width}×${current.height} px • ${current.formatLabel} • ${PdfSizeUtils.formatBytes(current.fileSizeBytes)}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

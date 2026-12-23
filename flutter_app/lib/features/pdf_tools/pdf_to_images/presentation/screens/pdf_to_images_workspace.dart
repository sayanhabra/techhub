import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/theme/app_colors.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/features/pdf_tools/pdf_to_images/domain/models/converted_image_model.dart';
import 'package:techhub_app/features/pdf_tools/pdf_to_images/presentation/screens/pdf_to_images_preview_screen.dart';
import 'package:techhub_app/features/pdf_tools/pdf_to_images/presentation/widgets/pdf_conversion_progress.dart';
import 'package:techhub_app/features/pdf_tools/pdf_to_images/presentation/widgets/pdf_conversion_result.dart';
import 'package:techhub_app/features/pdf_tools/pdf_to_images/presentation/widgets/pdf_document_info_card.dart';
import 'package:techhub_app/features/pdf_tools/pdf_to_images/presentation/widgets/pdf_image_settings.dart';
import 'package:techhub_app/features/pdf_tools/pdf_to_images/presentation/widgets/pdf_page_selection_grid.dart';
import 'package:techhub_app/features/pdf_tools/pdf_to_images/presentation/widgets/pdf_selection_area.dart';
import 'package:techhub_app/features/pdf_tools/pdf_to_images/providers/pdf_to_images_provider.dart';
import 'package:techhub_app/features/tools/data/image_export_service.dart';
import 'package:techhub_app/features/tools/presentation/widgets/tool_common_widgets.dart';
import 'package:techhub_app/techhub_icons/app_icons.dart';
import 'package:techhub_app/techhub_icons/techhub_icon.dart';

/// Offline PDF to Images workspace mapped to catalog slug `pdf-to-image`.
class PdfToImagesWorkspace extends ConsumerWidget {
  const PdfToImagesWorkspace({super.key, required this.toolName});

  final String toolName;

  void _showSnack(
    BuildContext context,
    String message, {
    bool isError = false,
  }) {
    final theme = Theme.of(context);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          backgroundColor: isError ? theme.colorScheme.error : null,
          content: Text(
            message,
            style: isError ? TextStyle(color: theme.colorScheme.onError) : null,
          ),
        ),
      );
  }

  String _mapSaveFailureMessage(ImageSaveErrorType type) {
    return switch (type) {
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
  }

  Future<void> _saveSingleImage(
    BuildContext context,
    PdfToImagesController controller,
    ConvertedImageModel image,
  ) async {
    final result = await controller.saveImageToGallery(image);
    if (!context.mounted || result == null) return;
    switch (result) {
      case ImageSaveSuccess():
        _showSnack(context, 'Saved ${image.outputFileName} to Gallery.');
      case ImageSaveFailure(:final type):
        _showSnack(context, _mapSaveFailureMessage(type), isError: true);
    }
  }

  Future<void> _saveAllImages(
    BuildContext context,
    PdfToImagesController controller,
  ) async {
    final summary = await controller.saveAllToGallery();
    if (!context.mounted) return;
    if (summary.saved == 0 && summary.failed == 0) return;
    if (summary.failed == 0) {
      _showSnack(
        context,
        'Saved ${summary.saved} image${summary.saved == 1 ? '' : 's'} to Gallery.',
      );
    } else if (summary.saved == 0) {
      _showSnack(
        context,
        'Unable to save converted images to Gallery.',
        isError: true,
      );
    } else {
      _showSnack(
        context,
        'Saved ${summary.saved} image(s); ${summary.failed} failed.',
        isError: true,
      );
    }
  }

  Future<void> _shareImages(
    BuildContext context,
    PdfToImagesController controller,
    List<ConvertedImageModel> targets, {
    String? subjectText,
  }) async {
    final outcome = await controller.shareImages(
      targets,
      subjectText: subjectText,
    );
    if (!context.mounted) return;
    if (outcome == PdfToImagesShareOutcome.cancelled) {
      _showSnack(context, 'Sharing cancelled.');
    } else if (outcome == PdfToImagesShareOutcome.failed) {
      _showSnack(
        context,
        'Unable to share converted image${targets.length > 1 ? 's' : ''}.',
        isError: true,
      );
    }
  }

  void _openPreview(
    BuildContext context,
    List<ConvertedImageModel> images,
    ConvertedImageModel target,
  ) {
    final idx = images.indexOf(target);
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => PdfToImagesPreviewScreen(
          images: images,
          initialIndex: idx < 0 ? 0 : idx,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colors = context.techHubColors;
    final state = ref.watch(pdfToImagesControllerProvider);
    final controller = ref.read(pdfToImagesControllerProvider.notifier);
    final doc = state.document;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TechHubCard(
          backgroundColor: colors.surfaceVariant,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          child: Row(
            children: [
              TechHubIcon(
                AppIcons.pdfToImage,
                size: 18,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  'Convert PDF pages to PNG, JPEG, or WebP images locally on your device.',
                  style: theme.textTheme.bodySmall,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        if (state.error != null) ...[
          ToolInlineError(message: state.error!.userMessage),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: controller.clearError,
              child: const Text('Dismiss'),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        PdfSelectionArea(
          hasDocument: doc != null,
          isBusy: state.isPicking || state.isConverting,
          onSelectOrReplace: controller.pickPdf,
          onRemove: controller.clearPdf,
        ),
        if (state.needsPassword) ...[
          const SizedBox(height: AppSpacing.md),
          _PasswordUnlockCard(
            isBusy: state.isPicking,
            onUnlock: controller.unlockWithPassword,
            onCancel: controller.clearPdf,
          ),
        ],
        if (doc != null) ...[
          const SizedBox(height: AppSpacing.md),
          PdfDocumentInfoCard(document: doc),
          const SizedBox(height: AppSpacing.md),
          PdfPageSelectionGrid(
            pages: state.pages,
            thumbnails: state.thumbnails,
            loadingThumbnails: state.loadingThumbnails,
            config: state.config,
            selectedCount: state.selectedPageCount,
            rangeError: state.rangeError,
            isLocked: state.isConverting,
            onConfigChanged: controller.updateConfig,
            onTogglePage: controller.togglePageSelection,
            onSelectAll: controller.selectAllPages,
            onDeselectAll: controller.deselectAllPages,
            onRequestThumbnail: controller.requestThumbnail,
          ),
          const SizedBox(height: AppSpacing.md),
          PdfImageSettings(
            config: state.config,
            referencePage: doc.pages.firstOrNull,
            isLocked: state.isConverting,
            onChanged: controller.updateConfig,
          ),
          const SizedBox(height: AppSpacing.md),
          TechHubPrimaryButton(
            label: state.isConverting
                ? 'Converting Pages...'
                : 'Convert ${state.selectedPageCount} Page${state.selectedPageCount == 1 ? '' : 's'} to ${state.config.formatLabel}',
            svgIcon: AppIcons.pdfToImage,
            isLoading: state.isConverting,
            isExpanded: true,
            onPressed: state.canConvert
                ? () => controller.convertPages(toolName: toolName)
                : null,
          ),
        ],
        if (state.isConverting && state.progress != null) ...[
          const SizedBox(height: AppSpacing.md),
          PdfConversionProgress(
            progress: state.progress!,
            onCancel: controller.cancelConversion,
          ),
        ],
        if (state.hasResults) ...[
          const SizedBox(height: AppSpacing.md),
          PdfConversionResult(
            images: state.convertedImages,
            totalOutputBytes: state.totalOutputBytes,
            durationMs: state.durationMs,
            sessionDirectoryPath: state.outputSessionDirectory,
            isExporting: state.isExporting,
            onPreviewImage: (img) =>
                _openPreview(context, state.convertedImages, img),
            onSaveImage: (img) => _saveSingleImage(context, controller, img),
            onShareImage: (img) => _shareImages(context, controller, [
              img,
            ], subjectText: img.outputFileName),
            onSaveAll: () => _saveAllImages(context, controller),
            onShareAll: () => _shareImages(
              context,
              controller,
              state.convertedImages,
              subjectText: '${doc?.fileName ?? 'PDF'} converted images',
            ),
            onConvertAnother: controller.clearPdf,
          ),
        ],
      ],
    );
  }
}

class _PasswordUnlockCard extends StatefulWidget {
  const _PasswordUnlockCard({
    required this.isBusy,
    required this.onUnlock,
    required this.onCancel,
  });

  final bool isBusy;
  final Future<void> Function(String password) onUnlock;
  final VoidCallback onCancel;

  @override
  State<_PasswordUnlockCard> createState() => _PasswordUnlockCardState();
}

class _PasswordUnlockCardState extends State<_PasswordUnlockCard> {
  final TextEditingController _passwordController = TextEditingController();
  bool _obscureText = true;

  @override
  void dispose() {
    _passwordController.dispose();
    super.dispose();
  }

  void _submit() {
    final value = _passwordController.text;
    if (value.isEmpty || widget.isBusy) return;
    widget.onUnlock(value);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return TechHubCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              TechHubIcon(
                AppIcons.lock,
                size: 18,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  'Password Protected PDF',
                  style: theme.textTheme.titleMedium,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Enter the PDF password to inspect pages and convert them to images.',
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: AppSpacing.sm),
          TextField(
            controller: _passwordController,
            obscureText: _obscureText,
            enabled: !widget.isBusy,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _submit(),
            decoration: InputDecoration(
              labelText: 'PDF Password',
              suffixIcon: IconButton(
                tooltip: _obscureText ? 'Show password' : 'Hide password',
                onPressed: () {
                  setState(() => _obscureText = !_obscureText);
                },
                icon: Icon(
                  _obscureText ? Icons.visibility : Icons.visibility_off,
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: widget.isBusy ? null : widget.onCancel,
                  child: const Text('Cancel'),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                flex: 2,
                child: TechHubPrimaryButton(
                  label: widget.isBusy ? 'Unlocking...' : 'Unlock PDF',
                  isLoading: widget.isBusy,
                  isExpanded: true,
                  onPressed: widget.isBusy ? null : _submit,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

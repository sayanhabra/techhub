import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/theme/app_colors.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/features/pdf_tools/images_to_pdf/presentation/screens/pdf_preview_screen.dart';
import 'package:techhub_app/features/pdf_tools/images_to_pdf/presentation/widgets/image_selection_area.dart';
import 'package:techhub_app/features/pdf_tools/images_to_pdf/presentation/widgets/pdf_generation_progress.dart';
import 'package:techhub_app/features/pdf_tools/images_to_pdf/presentation/widgets/pdf_generation_result.dart';
import 'package:techhub_app/features/pdf_tools/images_to_pdf/presentation/widgets/pdf_page_settings.dart';
import 'package:techhub_app/features/pdf_tools/images_to_pdf/presentation/widgets/selected_image_grid.dart';
import 'package:techhub_app/features/pdf_tools/images_to_pdf/providers/images_to_pdf_provider.dart';
import 'package:techhub_app/features/tools/presentation/widgets/tool_common_widgets.dart';
import 'package:techhub_app/techhub_icons/app_icons.dart';
import 'package:techhub_app/techhub_icons/techhub_icon.dart';

/// Offline Images to PDF workspace mapped to catalog slug `image-to-pdf`.
class ImagesToPdfWorkspace extends ConsumerWidget {
  const ImagesToPdfWorkspace({super.key, required this.toolName});

  final String toolName;

  Future<void> _showRenameDialog(
    BuildContext context,
    WidgetRef ref,
    String currentName,
  ) async {
    final cleanDefault = currentName.toLowerCase().endsWith('.pdf')
        ? currentName.substring(0, currentName.length - 4)
        : currentName;
    final textController = TextEditingController(text: cleanDefault);

    final desired = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Rename PDF'),
        content: TextField(
          controller: textController,
          autofocus: true,
          decoration: const InputDecoration(
            labelText: 'File Name',
            suffixText: '.pdf',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.of(dialogContext).pop(textController.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    textController.dispose();

    if (desired != null && desired.isNotEmpty && context.mounted) {
      final renamed = await ref
          .read(imagesToPdfControllerProvider.notifier)
          .renameGeneratedPdf(desired);
      if (renamed && context.mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(const SnackBar(content: Text('PDF file renamed.')));
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colors = context.techHubColors;
    final state = ref.watch(imagesToPdfControllerProvider);
    final controller = ref.read(imagesToPdfControllerProvider.notifier);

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
                AppIcons.imageToPdf,
                size: 18,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  'Combine multiple photos into a PDF offline. Original images stay untouched.',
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
        if (state.noticeMessage != null) ...[
          TechHubCard(
            backgroundColor: colors.accent.withValues(alpha: 0.12),
            padding: const EdgeInsets.all(AppSpacing.sm),
            child: Row(
              children: [
                TechHubIcon(AppIcons.warning, size: 18, color: colors.accent),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Text(
                    state.noticeMessage!,
                    style: theme.textTheme.bodySmall,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        ImageSelectionArea(
          selectedCount: state.selectedImages.length,
          isBusy: state.isPicking || state.isGenerating,
          onAddImages: controller.pickImages,
          onClearAll: controller.clearImages,
        ),
        const SizedBox(height: AppSpacing.md),
        SelectedImageGrid(
          images: state.selectedImages,
          isLocked: state.isGenerating,
          onReorder: controller.reorderImages,
          onRemove: controller.removeImage,
        ),
        const SizedBox(height: AppSpacing.md),
        PdfPageSettings(
          config: state.config,
          isLocked: state.isGenerating,
          onChanged: controller.updateConfig,
        ),
        const SizedBox(height: AppSpacing.md),
        TechHubPrimaryButton(
          label: state.isGenerating ? 'Generating PDF...' : 'Generate PDF',
          svgIcon: AppIcons.imageToPdf,
          isLoading: state.isGenerating,
          isExpanded: true,
          onPressed: state.canGenerate
              ? () => controller.generatePdf(toolName: toolName)
              : null,
        ),
        if (state.isGenerating && state.progress != null) ...[
          const SizedBox(height: AppSpacing.md),
          PdfGenerationProgress(
            progress: state.progress!,
            onCancel: controller.cancelGeneration,
          ),
        ],
        if (state.result != null && state.result!.isSuccess) ...[
          const SizedBox(height: AppSpacing.md),
          PdfGenerationResult(
            result: state.result!,
            isSharing: state.isSharing,
            onOpenPreview: () {
              final path = state.result!.outputFilePath;
              final name = state.result!.outputFileName ?? 'document.pdf';
              if (path == null) return;
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) =>
                      PdfPreviewScreen(filePath: path, fileName: name),
                ),
              );
            },
            onShare: () async {
              final outcome = await controller.shareGeneratedPdf();
              if (!context.mounted) return;
              if (outcome == PdfShareOutcome.cancelled) {
                ScaffoldMessenger.of(context)
                  ..hideCurrentSnackBar()
                  ..showSnackBar(
                    const SnackBar(content: Text('Sharing cancelled.')),
                  );
              } else if (outcome == PdfShareOutcome.failed) {
                ScaffoldMessenger.of(context)
                  ..hideCurrentSnackBar()
                  ..showSnackBar(
                    SnackBar(
                      backgroundColor: theme.colorScheme.error,
                      content: Text(
                        'Unable to share generated PDF.',
                        style: TextStyle(color: theme.colorScheme.onError),
                      ),
                    ),
                  );
              }
            },
            onRename: (name) => _showRenameDialog(context, ref, name),
            onCreateAnother: controller.createAnother,
          ),
        ],
      ],
    );
  }
}

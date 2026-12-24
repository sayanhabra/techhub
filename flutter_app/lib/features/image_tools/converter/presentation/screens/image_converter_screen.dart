import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/theme/app_colors.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/features/image_tools/converter/presentation/providers/image_converter_provider.dart';
import 'package:techhub_app/features/image_tools/converter/presentation/widgets/conversion_options_card.dart';
import 'package:techhub_app/features/image_tools/converter/presentation/widgets/conversion_result_view.dart';
import 'package:techhub_app/features/image_tools/presentation/widgets/image_tools_widgets.dart';
import 'package:techhub_app/techhub_icons/app_icons.dart';

/// Production Image Converter workspace built on Phase 11.1's shared foundation.
class ImageConverterScreen extends ConsumerWidget {
  const ImageConverterScreen({super.key, required this.toolName});

  final String toolName;

  void _showSnack(
    BuildContext context,
    String message, {
    required bool isError,
  }) {
    final theme = Theme.of(context);
    final colors = context.techHubColors;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          backgroundColor: isError ? theme.colorScheme.error : colors.success,
          content: Text(
            message,
            style: TextStyle(
              color: isError
                  ? theme.colorScheme.onError
                  : theme.colorScheme.onPrimary,
            ),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colors = context.techHubColors;
    final state = ref.watch(imageConverterControllerProvider);
    final controller = ref.read(imageConverterControllerProvider.notifier);

    ref.listen(
      imageConverterControllerProvider.select((s) => s.feedbackMessage),
      (prev, next) {
        if (next != null && next.isNotEmpty) {
          final isErr = ref
              .read(imageConverterControllerProvider)
              .feedbackIsError;
          _showSnack(context, next, isError: isErr);
          controller.clearFeedback();
        }
      },
    );

    final singleResult = state.singleResult;
    final batchResult = state.batchResult;
    final isShowingBatchResult =
        batchResult != null &&
        batchResult.totalRequested > 1 &&
        batchResult.results.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const ImagePrivacyBanner(
          message:
              'Converted completely offline with unique output filenames. Originals are never overwritten.',
        ),
        const SizedBox(height: AppSpacing.md),
        if (state.errorMessage != null) ...[
          ImageErrorState(
            message: state.errorMessage!,
            onDismiss: controller.clearError,
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        if (state.skippedMessages.isNotEmpty) ...[
          TechHubCard(
            borderColor: colors.accent.withValues(alpha: 0.4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Some files were skipped or adjusted',
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: colors.accent,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                for (final note in state.skippedMessages)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 2),
                    child: Text('• $note', style: theme.textTheme.bodySmall),
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        if (state.isBusy && state.progress != null) ...[
          ImageProcessingProgressCard(
            progress: state.progress!,
            onCancel: controller.cancelConversion,
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        if (singleResult != null) ...[
          ConversionSingleResultView(
            result: singleResult,
            showOriginal: state.showOriginalPreview,
            onTogglePreview: controller.togglePreviewMode,
            isExporting: state.isExporting,
            onSave: () => controller.saveSingleToGallery(singleResult),
            onShare: () => controller.shareSingle(singleResult),
            onRetry: () => controller.retryFailed(toolName: toolName),
            onConvertAnother: controller.reset,
          ),
        ] else if (isShowingBatchResult) ...[
          ConversionBatchResultView(
            batchResult: batchResult,
            isExporting: state.isExporting,
            onSaveAll: controller.saveAllToGallery,
            onShareAll: controller.shareAll,
            onRetryFailed: () => controller.retryFailed(toolName: toolName),
            onSaveItem: controller.saveSingleToGallery,
            onShareItem: controller.shareSingle,
            onConvertAnother: controller.reset,
          ),
        ] else ...[
          ImagePickerCard(
            title: state.hasSelection
                ? 'Add or replace images'
                : 'Select images to convert',
            subtitle:
                'Convert a single photo or multiple images sequentially into one target format.',
            supportedFormatsNote:
                'Input: JPEG, PNG, static WebP, static GIF, BMP. Output: JPEG, PNG, WebP, BMP. Animated GIFs and HEIC/HEIF are rejected.',
            singleActionLabel: 'Pick image',
            multipleActionLabel: 'Pick multiple',
            isBusy: state.isBusy,
            onPickSingle: controller.pickSingleImage,
            onPickMultiple: () => controller.pickMultipleImages(append: true),
          ),
          if (!state.hasSelection && !state.isBusy) ...[
            const SizedBox(height: AppSpacing.md),
            const ImageEmptyState(
              title: 'No images selected',
              subtitle:
                  'Select one or more supported images above to inspect their format and convert offline.',
            ),
          ],
          if (state.hasSelection) ...[
            const SizedBox(height: AppSpacing.md),
            ImageSelectionList(
              images: state.selectedImages,
              isLocked: state.isBusy,
              onRemoveAt: controller.removeSelectedAt,
              onClearAll: controller.reset,
            ),
            if (state.isSingleMode) ...[
              const SizedBox(height: AppSpacing.md),
              ImageMetadataCard(
                file: state.selectedImages.first,
                title: 'Original format & details',
              ),
            ],
            const SizedBox(height: AppSpacing.md),
            ConversionOptionsCard(
              config: state.config,
              selectedImages: state.selectedImages,
              isLocked: state.isBusy,
              onOutputFormatSelected: controller.setOutputFormat,
              onQualityChanged: controller.setQuality,
              onBackgroundColorSelected: controller.setBackgroundColor,
              onStripMetadataChanged: controller.setStripMetadata,
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: TechHubPrimaryButton(
                    label: state.isBatchMode
                        ? 'Convert ${state.selectedImages.length} to ${state.config.outputFormat.label}'
                        : 'Convert to ${state.config.outputFormat.label}',
                    svgIcon: AppIcons.imageConverter,
                    isLoading: state.isBusy,
                    isExpanded: true,
                    onPressed: state.isBusy
                        ? null
                        : () => controller.convert(toolName: toolName),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: TechHubSecondaryButton(
                    label: 'Reset',
                    svgIcon: AppIcons.refresh,
                    isExpanded: true,
                    onPressed: state.isBusy ? null : controller.reset,
                  ),
                ),
              ],
            ),
          ],
        ],
      ],
    );
  }
}

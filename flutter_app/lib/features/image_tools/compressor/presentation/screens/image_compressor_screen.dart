import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/theme/app_colors.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/features/image_tools/compressor/presentation/providers/image_compressor_provider.dart';
import 'package:techhub_app/features/image_tools/compressor/presentation/widgets/compression_batch_summary_card.dart';
import 'package:techhub_app/features/image_tools/compressor/presentation/widgets/compression_comparison_card.dart';
import 'package:techhub_app/features/image_tools/compressor/presentation/widgets/compression_options_card.dart';
import 'package:techhub_app/features/image_tools/compressor/presentation/widgets/compression_preset_selector.dart';
import 'package:techhub_app/features/image_tools/presentation/widgets/image_tools_widgets.dart';
import 'package:techhub_app/techhub_icons/app_icons.dart';

/// Production Image Compressor workspace built on Phase 11.1's shared foundation.
class ImageCompressorScreen extends ConsumerStatefulWidget {
  const ImageCompressorScreen({super.key, required this.toolName});

  final String toolName;

  @override
  ConsumerState<ImageCompressorScreen> createState() =>
      _ImageCompressorScreenState();
}

class _ImageCompressorScreenState extends ConsumerState<ImageCompressorScreen> {
  final TextEditingController _maxWidthController = TextEditingController();
  final TextEditingController _maxHeightController = TextEditingController();

  @override
  void dispose() {
    _maxWidthController.dispose();
    _maxHeightController.dispose();
    super.dispose();
  }

  void _showSnack(String message, {required bool isError}) {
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

  Future<void> _onCompress() async {
    await ref
        .read(imageCompressorControllerProvider.notifier)
        .compress(
          toolName: widget.toolName,
          maxWidthRaw: _maxWidthController.text,
          maxHeightRaw: _maxHeightController.text,
        );
  }

  Future<void> _onCompressAnother() async {
    _maxWidthController.clear();
    _maxHeightController.clear();
    await ref
        .read(imageCompressorControllerProvider.notifier)
        .compressAnother();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.techHubColors;
    final state = ref.watch(imageCompressorControllerProvider);
    final controller = ref.read(imageCompressorControllerProvider.notifier);

    ref.listen(
      imageCompressorControllerProvider.select((s) => s.feedbackMessage),
      (prev, next) {
        if (next != null && next.isNotEmpty && mounted) {
          final isErr = ref
              .read(imageCompressorControllerProvider)
              .feedbackIsError;
          _showSnack(next, isError: isErr);
          controller.clearFeedback();
        }
      },
    );

    final singleResult = state.singleResult;
    final batchResult = state.batchResult;
    final isShowingSingleResult = singleResult != null;
    final isShowingBatchResult =
        batchResult != null &&
        batchResult.totalRequested > 1 &&
        state.visibleResults.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const ImagePrivacyBanner(
          message:
              'Processed completely offline. Original images are never overwritten or deleted.',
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
            onCancel: controller.cancelCompression,
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        if (isShowingSingleResult) ...[
          CompressionComparisonCard(
            result: singleResult,
            showOriginal: state.showOriginalPreview,
            onTogglePreview: controller.togglePreviewMode,
            isKept:
                singleResult.outputFile != null &&
                state.keptOutputPaths.contains(
                  singleResult.outputFile!.filePath,
                ),
            isExporting: state.isExporting,
            onSave: () => controller.saveSingleToGallery(singleResult),
            onShare: () => controller.shareSingle(singleResult),
            onKeep: () {
              final path = singleResult.outputFile?.filePath;
              if (path != null) controller.keepOutput(path);
            },
            onDiscard: () {
              final path = singleResult.outputFile?.filePath;
              if (path != null) controller.discardOutput(path);
            },
            onCompressAnother: _onCompressAnother,
          ),
        ] else if (isShowingBatchResult) ...[
          CompressionBatchSummaryCard(
            batchResult: batchResult,
            visibleResults: state.visibleResults,
            isExporting: state.isExporting,
            onSaveAll: controller.saveAllToGallery,
            onShareAll: controller.shareAll,
            onSaveItem: controller.saveSingleToGallery,
            onShareItem: controller.shareSingle,
            onDiscardItem: controller.discardOutput,
            onCompressAnother: _onCompressAnother,
          ),
        ] else ...[
          ImagePickerCard(
            title: state.hasSelection
                ? 'Add or replace images'
                : 'Select images to compress',
            subtitle:
                'Pick a single photo or multiple images for sequential batch compression.',
            supportedFormatsNote:
                'Supports JPEG, PNG, static WebP, static GIF, BMP. Animated GIFs and HEIC/HEIF are rejected honestly.',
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
                  'Select one or more supported images above to inspect size, choose a preset, and compress offline.',
            ),
          ],
          if (state.hasSelection) ...[
            const SizedBox(height: AppSpacing.md),
            ImageSelectionList(
              images: state.selectedImages,
              isLocked: state.isBusy,
              onRemoveAt: controller.removeSelectedAt,
              onClearAll: controller.clearSelection,
            ),
            if (state.isSingleMode) ...[
              const SizedBox(height: AppSpacing.md),
              ImageMetadataCard(
                file: state.selectedImages.first,
                title: 'Original image details',
              ),
            ],
            const SizedBox(height: AppSpacing.md),
            CompressionPresetSelector(
              selectedPreset: state.config.preset,
              isLocked: state.isBusy,
              onSelected: controller.selectPreset,
            ),
            const SizedBox(height: AppSpacing.md),
            CompressionOptionsCard(
              config: state.config,
              selectedImages: state.selectedImages,
              maxWidthController: _maxWidthController,
              maxHeightController: _maxHeightController,
              isLocked: state.isBusy,
              onOutputFormatSelected: controller.setOutputFormat,
              onQualityChanged: controller.setQuality,
              onMaintainAspectRatioChanged: controller.setMaintainAspectRatio,
              onStripMetadataChanged: controller.setStripMetadata,
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: TechHubPrimaryButton(
                    label: state.isBatchMode
                        ? 'Compress ${state.selectedImages.length} images'
                        : 'Compress image',
                    svgIcon: AppIcons.imageCompressor,
                    isLoading: state.isBusy,
                    isExpanded: true,
                    onPressed: state.isBusy ? null : _onCompress,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: TechHubSecondaryButton(
                    label: 'Reset',
                    svgIcon: AppIcons.refresh,
                    isExpanded: true,
                    onPressed: state.isBusy ? null : _onCompressAnother,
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

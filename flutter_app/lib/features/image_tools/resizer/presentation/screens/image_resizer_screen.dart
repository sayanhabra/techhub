import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/theme/app_colors.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/features/image_tools/presentation/widgets/image_tools_widgets.dart';
import 'package:techhub_app/features/image_tools/resizer/domain/models/image_resize_mode.dart';
import 'package:techhub_app/features/image_tools/resizer/presentation/providers/image_resizer_provider.dart';
import 'package:techhub_app/features/image_tools/resizer/presentation/widgets/resize_mode_selector.dart';
import 'package:techhub_app/features/image_tools/resizer/presentation/widgets/resize_options_card.dart';
import 'package:techhub_app/features/image_tools/resizer/presentation/widgets/resize_result_card.dart';
import 'package:techhub_app/techhub_icons/app_icons.dart';

/// Production Image Resizer workspace built on Phase 11.1's shared foundation.
class ImageResizerScreen extends ConsumerStatefulWidget {
  const ImageResizerScreen({super.key, required this.toolName});

  final String toolName;

  @override
  ConsumerState<ImageResizerScreen> createState() => _ImageResizerScreenState();
}

class _ImageResizerScreenState extends ConsumerState<ImageResizerScreen> {
  final TextEditingController _widthController = TextEditingController();
  final TextEditingController _heightController = TextEditingController();
  final TextEditingController _percentageController = TextEditingController(
    text: '50',
  );

  /// Guards against recursive controller updates when aspect ratio is locked.
  bool _isSyncingDimensions = false;

  @override
  void dispose() {
    _widthController.dispose();
    _heightController.dispose();
    _percentageController.dispose();
    super.dispose();
  }

  void _syncControllersFromMeta(int width, int height) {
    _isSyncingDimensions = true;
    try {
      _widthController.text = width.toString();
      _heightController.text = height.toString();
    } finally {
      _isSyncingDimensions = false;
    }
  }

  void _onWidthChanged(String raw) {
    if (_isSyncingDimensions) return;
    final state = ref.read(imageResizerControllerProvider);
    final meta = state.selectedImages.length == 1
        ? state.selectedImages.first.metadata
        : null;
    if (!state.config.maintainAspectRatio || meta == null || meta.width <= 0) {
      return;
    }
    final w = int.tryParse(raw.trim());
    if (w == null || w <= 0) return;

    final computedH = ((w * meta.height) / meta.width).round().clamp(1, 12000);
    _isSyncingDimensions = true;
    try {
      _heightController.text = computedH.toString();
    } finally {
      _isSyncingDimensions = false;
    }
  }

  void _onHeightChanged(String raw) {
    if (_isSyncingDimensions) return;
    final state = ref.read(imageResizerControllerProvider);
    final meta = state.selectedImages.length == 1
        ? state.selectedImages.first.metadata
        : null;
    if (!state.config.maintainAspectRatio || meta == null || meta.height <= 0) {
      return;
    }
    final h = int.tryParse(raw.trim());
    if (h == null || h <= 0) return;

    final computedW = ((h * meta.width) / meta.height).round().clamp(1, 12000);
    _isSyncingDimensions = true;
    try {
      _widthController.text = computedW.toString();
    } finally {
      _isSyncingDimensions = false;
    }
  }

  void _onMaintainAspectRatioChanged(bool maintain) {
    ref
        .read(imageResizerControllerProvider.notifier)
        .setMaintainAspectRatio(maintain);
    if (maintain) {
      _onWidthChanged(_widthController.text);
    }
  }

  void _onResetToOriginal() {
    final state = ref.read(imageResizerControllerProvider);
    final meta = state.selectedImages.length == 1
        ? state.selectedImages.first.metadata
        : null;
    if (meta == null) return;
    _syncControllersFromMeta(meta.width, meta.height);
    ref
        .read(imageResizerControllerProvider.notifier)
        .setTargetDimensions(width: meta.width, height: meta.height);
  }

  void _onPercentageSelected(double pct) {
    _percentageController.text = pct.round().toString();
    ref.read(imageResizerControllerProvider.notifier).setPercentage(pct);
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

  Future<void> _onResize() async {
    await ref
        .read(imageResizerControllerProvider.notifier)
        .resize(
          toolName: widget.toolName,
          widthRaw: _widthController.text,
          heightRaw: _heightController.text,
          percentageRaw: _percentageController.text,
        );
  }

  Future<void> _onReset() async {
    _isSyncingDimensions = true;
    try {
      _widthController.clear();
      _heightController.clear();
      _percentageController.text = '50';
    } finally {
      _isSyncingDimensions = false;
    }
    await ref.read(imageResizerControllerProvider.notifier).reset();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.techHubColors;
    final state = ref.watch(imageResizerControllerProvider);
    final controller = ref.read(imageResizerControllerProvider.notifier);

    ref.listen(imageResizerControllerProvider.select((s) => s.selectedImages), (
      prev,
      next,
    ) {
      if (next.length == 1 && next.first.metadata != null) {
        final meta = next.first.metadata!;
        if (prev == null ||
            prev.length != 1 ||
            prev.first.filePath != next.first.filePath) {
          _syncControllersFromMeta(meta.width, meta.height);
        }
      }
    });

    ref.listen(
      imageResizerControllerProvider.select((s) => s.feedbackMessage),
      (prev, next) {
        if (next != null && next.isNotEmpty && mounted) {
          final isErr = ref
              .read(imageResizerControllerProvider)
              .feedbackIsError;
          _showSnack(next, isError: isErr);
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
              'Resized completely offline. Orientation is normalized before calculating final dimensions and originals are preserved.',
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
            onCancel: controller.cancelResize,
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        if (singleResult != null) ...[
          ResizeSingleResultCard(
            result: singleResult,
            showOriginal: state.showOriginalPreview,
            onTogglePreview: controller.togglePreviewMode,
            isExporting: state.isExporting,
            onSave: () => controller.saveSingleToGallery(singleResult),
            onShare: () => controller.shareSingle(singleResult),
            onResizeAnother: _onReset,
          ),
        ] else if (isShowingBatchResult) ...[
          ResizeBatchResultCard(
            batchResult: batchResult,
            isExporting: state.isExporting,
            onSaveAll: controller.saveAllToGallery,
            onShareAll: controller.shareAll,
            onSaveItem: controller.saveSingleToGallery,
            onShareItem: controller.shareSingle,
            onResizeAnother: _onReset,
          ),
        ] else ...[
          ImagePickerCard(
            title: state.hasSelection
                ? 'Add or replace images'
                : 'Select images to resize',
            subtitle:
                'Pick one image or multiple images for sequential batch resizing.',
            supportedFormatsNote:
                'Supports JPEG, PNG, static WebP, static GIF, BMP. Animated GIFs and HEIC/HEIF are rejected.',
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
                  'Select one or more supported images above to set custom pixels, percentage scale, or reference presets.',
            ),
          ],
          if (state.hasSelection) ...[
            const SizedBox(height: AppSpacing.md),
            ImageSelectionList(
              images: state.selectedImages,
              isLocked: state.isBusy,
              onRemoveAt: controller.removeSelectedAt,
              onClearAll: _onReset,
            ),
            if (state.isSingleMode) ...[
              const SizedBox(height: AppSpacing.md),
              ImagePreviewCard(
                filePath: state.selectedImages.first.filePath,
                badgeText: 'Original',
                caption:
                    state.selectedImages.first.metadata?.dimensions.formatted,
                height: 200,
              ),
              const SizedBox(height: AppSpacing.md),
              ImageMetadataCard(
                file: state.selectedImages.first,
                title: 'Original image details',
              ),
            ],
            const SizedBox(height: AppSpacing.md),
            ResizeModeSelector(
              config: state.config,
              percentageController: _percentageController,
              isLocked: state.isBusy,
              onModeChanged: (mode) {
                controller.setMode(mode);
                if (mode == ImageResizeToolMode.customDimensions &&
                    state.isSingleMode &&
                    state.selectedImages.first.metadata != null &&
                    _widthController.text.isEmpty) {
                  final meta = state.selectedImages.first.metadata!;
                  _syncControllersFromMeta(meta.width, meta.height);
                }
              },
              onPercentageSelected: _onPercentageSelected,
              onPresetSelected: (preset) {
                controller.setPreset(preset);
                if (preset.hasFixedDimensions) {
                  _syncControllersFromMeta(preset.width!, preset.height!);
                }
              },
            ),
            const SizedBox(height: AppSpacing.md),
            ResizeOptionsCard(
              config: state.config,
              selectedImages: state.selectedImages,
              widthController: _widthController,
              heightController: _heightController,
              isLocked: state.isBusy,
              onWidthChanged: _onWidthChanged,
              onHeightChanged: _onHeightChanged,
              onMaintainAspectRatioChanged: _onMaintainAspectRatioChanged,
              onResetToOriginal: _onResetToOriginal,
              onOutputFormatSelected: controller.setOutputFormat,
              onQualityChanged: controller.setQuality,
              onStripMetadataChanged: controller.setStripMetadata,
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: TechHubPrimaryButton(
                    label: state.isBatchMode
                        ? 'Resize ${state.selectedImages.length} images'
                        : 'Resize image',
                    svgIcon: AppIcons.imageResizer,
                    isLoading: state.isBusy,
                    isExpanded: true,
                    onPressed: state.isBusy ? null : _onResize,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: TechHubSecondaryButton(
                    label: 'Reset',
                    svgIcon: AppIcons.refresh,
                    isExpanded: true,
                    onPressed: state.isBusy ? null : _onReset,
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

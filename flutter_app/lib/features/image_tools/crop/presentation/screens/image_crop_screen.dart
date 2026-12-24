import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/theme/app_colors.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/features/image_tools/crop/domain/models/image_crop_state.dart';
import 'package:techhub_app/features/image_tools/crop/presentation/providers/image_crop_provider.dart';
import 'package:techhub_app/features/image_tools/crop/presentation/widgets/crop_controls_panel.dart';
import 'package:techhub_app/features/image_tools/crop/presentation/widgets/crop_result_view.dart';
import 'package:techhub_app/features/image_tools/crop/presentation/widgets/interactive_crop_canvas.dart';
import 'package:techhub_app/features/image_tools/presentation/widgets/image_tools_widgets.dart';
import 'package:techhub_app/techhub_icons/app_icons.dart';

/// Production Image Crop & Rotate workspace built on Phase 11.1's shared foundation.
class ImageCropScreen extends ConsumerStatefulWidget {
  const ImageCropScreen({super.key, required this.toolName});

  final String toolName;

  @override
  ConsumerState<ImageCropScreen> createState() => _ImageCropScreenState();
}

class _ImageCropScreenState extends ConsumerState<ImageCropScreen> {
  final TextEditingController _ratioWController = TextEditingController(
    text: '16',
  );
  final TextEditingController _ratioHController = TextEditingController(
    text: '9',
  );

  @override
  void dispose() {
    _ratioWController.dispose();
    _ratioHController.dispose();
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

  void _applyCustomRatio() {
    final w = double.tryParse(_ratioWController.text.trim());
    final h = double.tryParse(_ratioHController.text.trim());
    if (w == null || h == null || w <= 0 || h <= 0) {
      _showSnack('Enter positive numbers for custom ratio.', isError: true);
      return;
    }
    ref
        .read(imageCropControllerProvider.notifier)
        .setCustomAspectRatio(width: w, height: h);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.techHubColors;
    final state = ref.watch(imageCropControllerProvider);
    final controller = ref.read(imageCropControllerProvider.notifier);

    ref.listen(
      imageCropControllerProvider.select((s) => s.feedbackMessage),
      (prev, next) {
        if (next != null && next.isNotEmpty && mounted) {
          final isErr = ref.read(imageCropControllerProvider).feedbackIsError;
          _showSnack(next, isError: isErr);
          controller.clearFeedback();
        }
      },
    );

    final selectedImage = state.selectedImage;
    final meta = selectedImage?.metadata;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const ImagePrivacyBanner(
          message:
              'Processed completely offline. Transformations are previewed without re-encoding and originals are never modified.',
        ),
        const SizedBox(height: AppSpacing.md),
        if (state.errorMessage != null) ...[
          ImageErrorState(
            message: state.errorMessage!,
            onDismiss: controller.clearError,
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        if (state.isBusy) ...[
          TechHubCard(
            child: Row(
              children: [
                const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2.5),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    state.status.displayLabel,
                    style: theme.textTheme.bodyMedium,
                  ),
                ),
                TextButton(
                  onPressed: controller.cancelOperation,
                  child: const Text('Cancel'),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        if (state.status == ImageCropStatus.completed &&
            state.result != null) ...[
          CropResultView(
            result: state.result!,
            isExporting: state.isExporting,
            onSave: controller.saveToGallery,
            onShare: controller.shareOutput,
            onEditAgain: controller.editAgain,
            onPickAnother: controller.resetAll,
          ),
        ] else if (selectedImage == null || meta == null) ...[
          ImagePickerCard(
            title: 'Select an image to crop or rotate',
            subtitle:
                'Drag corners or move the crop frame, rotate 90°, flip, and export offline.',
            supportedFormatsNote:
                'Supports JPEG, PNG, static WebP, static GIF, BMP. Animated GIFs and HEIC/HEIF are rejected.',
            singleActionLabel: 'Pick image',
            isBusy: state.isBusy,
            onPickSingle: controller.pickImage,
          ),
          if (!state.isBusy) ...[
            const SizedBox(height: AppSpacing.md),
            const ImageEmptyState(
              title: 'No image selected',
              subtitle:
                  'Choose an image above to open the interactive crop & rotate editor.',
            ),
          ],
        ] else ...[
          InteractiveCropCanvas(
            filePath: selectedImage.filePath,
            imageWidth: meta.width,
            imageHeight: meta.height,
            config: state.config,
            onCropRectChanged: controller.updateCropRect,
          ),
          const SizedBox(height: AppSpacing.md),
          CropControlsPanel(
            config: state.config,
            customRatioWController: _ratioWController,
            customRatioHController: _ratioHController,
            hasSourceAlpha: meta.hasTransparency == true,
            isLocked: state.isBusy,
            onAspectPresetSelected: controller.selectAspectPreset,
            onApplyCustomRatio: _applyCustomRatio,
            onRotateClockwise: controller.rotateClockwise,
            onRotateAnticlockwise: controller.rotateAnticlockwise,
            onFlipHorizontal: controller.toggleFlipHorizontal,
            onFlipVertical: controller.toggleFlipVertical,
            onResetTransformations: controller.resetTransformations,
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
                  label: 'Apply & save',
                  svgIcon: AppIcons.imageCrop,
                  isLoading: state.isBusy,
                  isExpanded: true,
                  onPressed: state.isBusy
                      ? null
                      : () => controller.apply(toolName: widget.toolName),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: TechHubSecondaryButton(
                  label: 'Cancel',
                  svgIcon: AppIcons.close,
                  isExpanded: true,
                  onPressed: state.isBusy
                      ? controller.cancelOperation
                      : controller.resetAll,
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

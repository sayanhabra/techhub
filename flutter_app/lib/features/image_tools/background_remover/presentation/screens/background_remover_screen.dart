import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:techhub_app/core/constants/app_radii.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/theme/app_colors.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/features/image_tools/background_remover/domain/models/background_removal_state.dart';
import 'package:techhub_app/features/image_tools/background_remover/presentation/providers/background_remover_provider.dart';
import 'package:techhub_app/features/image_tools/background_remover/presentation/widgets/background_options_card.dart';
import 'package:techhub_app/features/image_tools/background_remover/presentation/widgets/checkerboard_preview.dart';
import 'package:techhub_app/features/image_tools/presentation/utils/image_file_size_formatter.dart';
import 'package:techhub_app/features/image_tools/presentation/widgets/image_tools_widgets.dart';
import 'package:techhub_app/techhub_icons/app_icons.dart';
import 'package:techhub_app/techhub_icons/techhub_icon.dart';

/// Phase 11.6 AI Background Remover screen.
///
/// Honestly disables live removal when no verified, commercially licensed
/// on-device segmentation model is bundled — never fakes segmentation or
/// uploads user photos to external servers.
class BackgroundRemoverScreen extends ConsumerWidget {
  const BackgroundRemoverScreen({super.key, required this.toolName});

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
    final state = ref.watch(backgroundRemoverControllerProvider);
    final controller = ref.read(backgroundRemoverControllerProvider.notifier);

    ref.listen(
      backgroundRemoverControllerProvider.select((s) => s.feedbackMessage),
      (prev, next) {
        if (next != null && next.isNotEmpty) {
          final isErr = ref
              .read(backgroundRemoverControllerProvider)
              .feedbackIsError;
          _showSnack(context, next, isError: isErr);
          controller.clearFeedback();
        }
      },
    );

    final selectedImage = state.selectedImage;
    final result = state.result;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const ImagePrivacyBanner(
          message:
              'On-device only. TechHub+ never uploads your personal images to third-party background removal servers.',
        ),
        const SizedBox(height: AppSpacing.md),
        if (state.modelStatus == BackgroundModelStatus.unavailable ||
            state.modelStatus == BackgroundModelStatus.error) ...[
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: colors.accent.withValues(alpha: 0.12),
              borderRadius: AppRadii.card,
              border: Border.all(color: colors.accent.withValues(alpha: 0.45)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    TechHubIcon(
                      AppIcons.warning,
                      size: 20,
                      color: colors.accent,
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Expanded(
                      child: Text(
                        'On-device AI model unavailable',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  state.modelUnavailableReason ??
                      'No verified commercial-safe segmentation model is currently bundled in this build.',
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Candidate offline options documented in docs/image_tools_architecture.md: '
                  'U²-Net portable (Apache-2.0, ~4.5 MB ONNX) or MODNet (Apache-2.0, ~25 MB ONNX) '
                  'or Android Play Services ML Kit Subject Segmentation (minSdk 24, Android-only).',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        if (state.errorMessage != null) ...[
          ImageErrorState(
            message: state.errorMessage!,
            onDismiss: controller.clearError,
            onRetry: state.canRunRemoval
                ? () => controller.removeBackground(toolName: toolName)
                : null,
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
                    state.runStatus == BackgroundRemovalRunStatus.loadingModel
                        ? 'Loading on-device model...'
                        : state.runStatus ==
                              BackgroundRemovalRunStatus.compositing
                        ? 'Compositing background...'
                        : 'Removing background on device...',
                    style: theme.textTheme.bodyMedium,
                  ),
                ),
                TextButton(
                  onPressed: controller.cancelActive,
                  child: const Text('Cancel'),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        if (result != null &&
            result.isSuccess &&
            result.outputFile != null) ...[
          SegmentedButton<bool>(
            segments: const [
              ButtonSegment<bool>(
                value: false,
                label: Text('Processed'),
                icon: Icon(Icons.auto_fix_high_rounded, size: 18),
              ),
              ButtonSegment<bool>(
                value: true,
                label: Text('Original'),
                icon: Icon(Icons.image_outlined, size: 18),
              ),
            ],
            selected: {state.showOriginalPreview},
            onSelectionChanged: (sel) =>
                controller.togglePreviewMode(sel.first),
          ),
          const SizedBox(height: AppSpacing.sm),
          CheckerboardPreview(
            filePath: state.showOriginalPreview
                ? result.originalFile.filePath
                : result.outputFile!.filePath,
            badgeText: state.showOriginalPreview ? 'Original' : 'Cutout',
            height: 260,
          ),
          const SizedBox(height: AppSpacing.md),
          TechHubCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  '${result.outputFile!.fileName} • ${ImageFileSizeFormatter.formatBytes(result.outputSizeBytes ?? 0)}',
                  style: theme.textTheme.titleSmall,
                ),
                if (result.outputDimensions != null)
                  Text(
                    result.outputDimensions!.formatted,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    Expanded(
                      child: TechHubPrimaryButton(
                        label: 'Save',
                        svgIcon: AppIcons.download,
                        isLoading: state.isExporting,
                        isExpanded: true,
                        onPressed: state.isExporting
                            ? null
                            : controller.saveToGallery,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: TechHubSecondaryButton(
                        label: 'Share',
                        svgIcon: AppIcons.share,
                        isExpanded: true,
                        onPressed: state.isExporting
                            ? null
                            : controller.shareOutput,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                TechHubSecondaryButton(
                  label: 'Process another image',
                  svgIcon: AppIcons.refresh,
                  isExpanded: true,
                  onPressed: controller.reset,
                ),
              ],
            ),
          ),
        ] else ...[
          ImagePickerCard(
            title: selectedImage != null
                ? 'Selected image ready'
                : 'Select a photo',
            subtitle:
                'Choose a subject photo to preview options. Live AI removal activates once an on-device model is bundled.',
            supportedFormatsNote:
                'Supports JPEG, PNG, static WebP, static GIF, BMP. Animated GIFs and HEIC/HEIF are rejected.',
            singleActionLabel: 'Pick image',
            isBusy: state.isBusy,
            onPickSingle: controller.pickImage,
          ),
          if (selectedImage != null) ...[
            const SizedBox(height: AppSpacing.md),
            CheckerboardPreview(
              filePath: selectedImage.filePath,
              badgeText: 'Original',
              height: 220,
            ),
            const SizedBox(height: AppSpacing.md),
            ImageMetadataCard(file: selectedImage, title: 'Image details'),
          ],
          const SizedBox(height: AppSpacing.md),
          BackgroundOptionsCard(
            config: state.config,
            isLocked: state.isBusy,
            onModeSelected: controller.setBackgroundMode,
            onColorSelected: controller.setCustomColor,
            onPickBackgroundImage: controller.pickBackgroundImage,
            onEdgeSmoothingChanged: controller.setEdgeSmoothing,
            onOutputFormatSelected: controller.setOutputFormat,
          ),
          const SizedBox(height: AppSpacing.md),
          TechHubPrimaryButton(
            label: state.isModelAvailable
                ? 'Remove background'
                : 'Model unavailable in this build',
            svgIcon: AppIcons.backgroundRemover,
            isLoading: state.isBusy,
            isExpanded: true,
            onPressed: state.canRunRemoval
                ? () => controller.removeBackground(toolName: toolName)
                : null,
          ),
        ],
      ],
    );
  }
}

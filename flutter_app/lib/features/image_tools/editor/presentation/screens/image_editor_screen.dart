import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:techhub_app/core/constants/app_radii.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/theme/app_colors.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/features/image_tools/crop/domain/models/crop_aspect_ratio_preset.dart';
import 'package:techhub_app/features/image_tools/crop/presentation/widgets/crop_result_view.dart';
import 'package:techhub_app/features/image_tools/crop/presentation/widgets/interactive_crop_canvas.dart';
import 'package:techhub_app/features/image_tools/editor/domain/models/image_editor_state.dart';
import 'package:techhub_app/features/image_tools/editor/presentation/providers/image_editor_provider.dart';
import 'package:techhub_app/features/image_tools/editor/presentation/widgets/editor_adjustments_panel.dart';
import 'package:techhub_app/features/image_tools/editor/presentation/widgets/editor_export_panel.dart';
import 'package:techhub_app/features/image_tools/editor/presentation/widgets/editor_filters_panel.dart';
import 'package:techhub_app/features/image_tools/presentation/widgets/image_tools_widgets.dart';
import 'package:techhub_app/techhub_icons/app_icons.dart';

enum _EditorTab { adjust, filters, crop, export }

/// Production non-destructive offline Image Editor built on Phase 11.1 & 11.5.
class ImageEditorScreen extends ConsumerStatefulWidget {
  const ImageEditorScreen({super.key, required this.toolName});

  final String toolName;

  @override
  ConsumerState<ImageEditorScreen> createState() => _ImageEditorScreenState();
}

class _ImageEditorScreenState extends ConsumerState<ImageEditorScreen> {
  _EditorTab _activeTab = _EditorTab.adjust;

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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.techHubColors;
    final state = ref.watch(imageEditorControllerProvider);
    final controller = ref.read(imageEditorControllerProvider.notifier);

    ref.listen(
      imageEditorControllerProvider.select((s) => s.feedbackMessage),
      (prev, next) {
        if (next != null && next.isNotEmpty && mounted) {
          final isErr = ref.read(imageEditorControllerProvider).feedbackIsError;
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
              'Non-destructive offline editing. Sliders update a downsampled preview; full resolution is encoded only on export.',
        ),
        const SizedBox(height: AppSpacing.md),
        if (state.errorMessage != null) ...[
          ImageErrorState(
            message: state.errorMessage!,
            onDismiss: controller.clearError,
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        if (state.status == ImageEditorStatus.completed &&
            state.result != null) ...[
          CropResultView(
            result: state.result!,
            isExporting: state.isExportingFile,
            onSave: controller.saveToGallery,
            onShare: controller.shareOutput,
            onEditAgain: controller.backToEditor,
            onPickAnother: controller.resetAll,
          ),
        ] else if (selectedImage == null || meta == null) ...[
          ImagePickerCard(
            title: 'Select an image to edit',
            subtitle:
                'Tune brightness, contrast, filters, blur, vignette, crop, rotate & flip offline.',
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
              subtitle: 'Choose a supported photo above to start editing.',
            ),
          ],
        ] else ...[
          // Preview stage (switches to InteractiveCropCanvas in Crop tab).
          if (_activeTab == _EditorTab.crop)
            InteractiveCropCanvas(
              filePath: selectedImage.filePath,
              imageWidth: meta.width,
              imageHeight: meta.height,
              config: state.config.toCropConfig(),
              onCropRectChanged: controller.updateCropRect,
            )
          else
            _EditorPreviewStage(
              bytes: state.showBeforeOriginal
                  ? state.originalPreviewBytes
                  : state.previewBytes,
              isRendering: state.isRenderingPreview,
              showBeforeOriginal: state.showBeforeOriginal,
              onToggleBeforeOriginal: controller.toggleBeforeOriginal,
            ),
          const SizedBox(height: AppSpacing.sm),
          // Undo / Redo / Reset toolbar.
          Row(
            children: [
              IconButton(
                tooltip: 'Undo',
                onPressed: state.canUndo && !state.isBusy
                    ? controller.undo
                    : null,
                icon: const Icon(Icons.undo_rounded),
              ),
              IconButton(
                tooltip: 'Redo',
                onPressed: state.canRedo && !state.isBusy
                    ? controller.redo
                    : null,
                icon: const Icon(Icons.redo_rounded),
              ),
              const Spacer(),
              TextButton.icon(
                onPressed: state.config.hasEdits && !state.isBusy
                    ? controller.resetEdits
                    : null,
                icon: const Icon(Icons.restore_rounded, size: 18),
                label: const Text('Reset'),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          // Category tabs.
          SegmentedButton<_EditorTab>(
            segments: const [
              ButtonSegment(value: _EditorTab.adjust, label: Text('Adjust')),
              ButtonSegment(value: _EditorTab.filters, label: Text('Filters')),
              ButtonSegment(value: _EditorTab.crop, label: Text('Crop')),
              ButtonSegment(value: _EditorTab.export, label: Text('Export')),
            ],
            selected: {_activeTab},
            onSelectionChanged: (sel) => setState(() => _activeTab = sel.first),
          ),
          const SizedBox(height: AppSpacing.md),
          if (_activeTab == _EditorTab.adjust)
            EditorAdjustmentsPanel(
              adjustments: state.config.adjustments,
              isLocked: state.isBusy,
              onChangeStart: controller.beginAdjustmentSession,
              onChanged: (next) =>
                  controller.updateAdjustments(next, recordUndo: false),
              onToggleGrayscale: (v) => controller.updateAdjustments(
                state.config.adjustments.copyWith(grayscale: v),
              ),
              onToggleSepia: (v) => controller.updateAdjustments(
                state.config.adjustments.copyWith(sepia: v),
              ),
            )
          else if (_activeTab == _EditorTab.filters)
            EditorFiltersPanel(
              selectedFilter: state.config.filter,
              isLocked: state.isBusy,
              onSelected: controller.applyFilter,
            )
          else if (_activeTab == _EditorTab.crop)
            TechHubCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Rotate & flip', style: theme.textTheme.titleSmall),
                  const SizedBox(height: AppSpacing.xs),
                  Wrap(
                    spacing: AppSpacing.xs,
                    runSpacing: AppSpacing.xs,
                    children: [
                      ActionChip(
                        avatar: const Icon(Icons.rotate_left_rounded, size: 18),
                        label: const Text('Left'),
                        onPressed: state.isBusy
                            ? null
                            : controller.rotateAnticlockwise,
                      ),
                      ActionChip(
                        avatar: const Icon(Icons.rotate_right_rounded, size: 18),
                        label: const Text('Right'),
                        onPressed: state.isBusy
                            ? null
                            : controller.rotateClockwise,
                      ),
                      FilterChip(
                        avatar: const Icon(Icons.flip_rounded, size: 18),
                        label: const Text('Flip H'),
                        selected: state.config.flipHorizontal,
                        onSelected: state.isBusy
                            ? null
                            : (_) => controller.toggleFlipHorizontal(),
                      ),
                      FilterChip(
                        avatar: const Icon(
                          Icons.flip_camera_android_rounded,
                          size: 18,
                        ),
                        label: const Text('Flip V'),
                        selected: state.config.flipVertical,
                        onSelected: state.isBusy
                            ? null
                            : (_) => controller.toggleFlipVertical(),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text('Aspect ratio', style: theme.textTheme.titleSmall),
                  const SizedBox(height: AppSpacing.xs),
                  Wrap(
                    spacing: AppSpacing.xs,
                    runSpacing: AppSpacing.xs,
                    children: [
                      for (final preset in CropAspectRatioPreset.values.where(
                        (p) => p != CropAspectRatioPreset.custom,
                      ))
                        ChoiceChip(
                          label: Text(preset.label),
                          selected: state.config.aspectPreset == preset,
                          onSelected: state.isBusy
                              ? null
                              : (_) => controller.selectAspectPreset(preset),
                        ),
                    ],
                  ),
                ],
              ),
            )
          else
            EditorExportPanel(
              config: state.config,
              hasSourceAlpha: meta.hasTransparency == true,
              isLocked: state.isBusy,
              onFormatSelected: controller.setOutputFormat,
              onQualityChanged: controller.setQuality,
              onStripMetadataChanged: controller.setStripMetadata,
              onExport: () => controller.exportImage(toolName: widget.toolName),
            ),
          if (_activeTab != _EditorTab.export) ...[
            const SizedBox(height: AppSpacing.md),
            TechHubPrimaryButton(
              label: 'Export image',
              svgIcon: AppIcons.save,
              isLoading: state.isBusy,
              isExpanded: true,
              onPressed: state.isBusy
                  ? null
                  : () => controller.exportImage(toolName: widget.toolName),
            ),
          ],
        ],
      ],
    );
  }
}

class _EditorPreviewStage extends StatelessWidget {
  const _EditorPreviewStage({
    required this.bytes,
    required this.isRendering,
    required this.showBeforeOriginal,
    required this.onToggleBeforeOriginal,
  });

  final Uint8List? bytes;
  final bool isRendering;
  final bool showBeforeOriginal;
  final ValueChanged<bool> onToggleBeforeOriginal;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.techHubColors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          height: 280,
          width: double.infinity,
          decoration: BoxDecoration(
            color: colors.surfaceVariant,
            borderRadius: AppRadii.card,
            border: Border.all(color: colors.border),
          ),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (bytes != null)
                Image.memory(
                  bytes!,
                  fit: BoxFit.contain,
                  gaplessPlayback: true,
                )
              else
                const Center(child: CircularProgressIndicator()),
              if (isRendering)
                Positioned(
                  right: 10,
                  top: 10,
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.55),
                      shape: BoxShape.circle,
                    ),
                    child: const SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              Positioned(
                left: 10,
                bottom: 10,
                child: ActionChip(
                  avatar: Icon(
                    showBeforeOriginal
                        ? Icons.visibility_outlined
                        : Icons.compare_rounded,
                    size: 16,
                  ),
                  label: Text(showBeforeOriginal ? 'Before' : 'After'),
                  onPressed: () => onToggleBeforeOriginal(!showBeforeOriginal),
                ),
              ),
            ],
          ),
        ),
        if (showBeforeOriginal)
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.xxs),
            child: Text(
              'Showing original image for comparison.',
              style: theme.textTheme.labelSmall?.copyWith(
                color: colors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
          ),
      ],
    );
  }
}

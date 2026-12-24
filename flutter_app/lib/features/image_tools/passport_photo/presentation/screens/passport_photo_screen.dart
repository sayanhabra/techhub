import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:techhub_app/core/constants/app_radii.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/theme/app_colors.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/features/image_tools/crop/domain/models/image_crop_config.dart';
import 'package:techhub_app/features/image_tools/crop/presentation/widgets/interactive_crop_canvas.dart';
import 'package:techhub_app/features/image_tools/passport_photo/domain/models/passport_photo_config.dart';
import 'package:techhub_app/features/image_tools/passport_photo/domain/models/passport_photo_preset.dart';
import 'package:techhub_app/features/image_tools/passport_photo/domain/models/passport_photo_state.dart';
import 'package:techhub_app/features/image_tools/passport_photo/domain/models/passport_sheet_config.dart';
import 'package:techhub_app/features/image_tools/passport_photo/presentation/providers/passport_photo_provider.dart';
import 'package:techhub_app/features/image_tools/passport_photo/presentation/widgets/sheet_layout_preview.dart';
import 'package:techhub_app/features/image_tools/presentation/utils/image_file_size_formatter.dart';
import 'package:techhub_app/features/image_tools/presentation/widgets/image_tools_widgets.dart';
import 'package:techhub_app/techhub_icons/app_icons.dart';

/// 8-step offline Passport Size Photo Maker reusing Phase 11.1, 11.5 & 11.6.
class PassportPhotoScreen extends ConsumerStatefulWidget {
  const PassportPhotoScreen({super.key, required this.toolName});

  final String toolName;

  @override
  ConsumerState<PassportPhotoScreen> createState() =>
      _PassportPhotoScreenState();
}

class _PassportPhotoScreenState extends ConsumerState<PassportPhotoScreen> {
  final TextEditingController _customWController = TextEditingController(
    text: '35',
  );
  final TextEditingController _customHController = TextEditingController(
    text: '45',
  );
  final TextEditingController _customDpiController = TextEditingController(
    text: '300',
  );
  final TextEditingController _sheetWController = TextEditingController(
    text: '210',
  );
  final TextEditingController _sheetHController = TextEditingController(
    text: '297',
  );

  @override
  void dispose() {
    _customWController.dispose();
    _customHController.dispose();
    _customDpiController.dispose();
    _sheetWController.dispose();
    _sheetHController.dispose();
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

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(passportPhotoControllerProvider);
    final controller = ref.read(passportPhotoControllerProvider.notifier);

    ref.listen(
      passportPhotoControllerProvider.select((s) => s.feedbackMessage),
      (prev, next) {
        if (next != null && next.isNotEmpty && mounted) {
          final isErr = ref
              .read(passportPhotoControllerProvider)
              .feedbackIsError;
          _showSnack(next, isError: isErr);
          controller.clearFeedback();
        }
      },
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const ImagePrivacyBanner(
          message:
              'On-device processing only. Passport photos never leave your device. Verify official authority rules before submission.',
        ),
        const SizedBox(height: AppSpacing.md),
        // Step bar.
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final step in PassportStep.values)
                Padding(
                  padding: const EdgeInsets.only(right: AppSpacing.xs),
                  child: ChoiceChip(
                    label: Text('${step.index + 1}. ${step.title}'),
                    selected: state.step == step,
                    onSelected:
                        state.hasImage || step == PassportStep.selectPhoto
                        ? (_) => controller.goToStep(step)
                        : null,
                  ),
                ),
            ],
          ),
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
          const TechHubCard(
            child: Row(
              children: [
                SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2.5),
                ),
                SizedBox(width: AppSpacing.sm),
                Expanded(child: Text('Processing on device...')),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        _buildCurrentStep(context, state, controller),
      ],
    );
  }

  Widget _buildCurrentStep(
    BuildContext context,
    PassportPhotoState state,
    PassportPhotoController controller,
  ) {
    final theme = Theme.of(context);
    final colors = context.techHubColors;
    final px = state.config.outputPixelDimensions;

    switch (state.step) {
      case PassportStep.selectPhoto:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ImagePickerCard(
              title: 'Select portrait photo',
              subtitle:
                  'Choose a clear front-facing photo from your gallery. Manual crop and resize work fully offline.',
              supportedFormatsNote:
                  'Supports JPEG, PNG, static WebP, BMP. Animated images and HEIC/HEIF are rejected.',
              singleActionLabel: 'Pick from gallery',
              isBusy: state.isBusy,
              onPickSingle: controller.pickPhoto,
            ),
            if (state.selectedImage != null) ...[
              const SizedBox(height: AppSpacing.md),
              ImageMetadataCard(file: state.selectedImage!),
              const SizedBox(height: AppSpacing.md),
              TechHubPrimaryButton(
                label: 'Next: Photo size',
                svgIcon: AppIcons.forward,
                isExpanded: true,
                onPressed: controller.nextStep,
              ),
            ],
          ],
        );

      case PassportStep.selectSize:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TechHubCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Photo size preset', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 2),
                  Text(
                    'Official requirements may vary by authority. Confirm specifications before submission — TechHub+ does not guarantee official acceptance.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  RadioGroup<PassportPhotoPreset>(
                    groupValue: state.config.preset,
                    onChanged: (v) {
                      if (v == null) return;
                      controller.selectPreset(v);
                      _customWController.text = v.width.toString();
                      _customHController.text = v.height.toString();
                    },
                    child: Column(
                      children: [
                        for (final preset in PassportPhotoPreset.values)
                          RadioListTile<PassportPhotoPreset>(
                            contentPadding: EdgeInsets.zero,
                            value: preset,
                            title: Text(preset.label),
                            subtitle: Text(preset.subtitle),
                          ),
                      ],
                    ),
                  ),
                  if (state.config.preset.isCustom) ...[
                    const SizedBox(height: AppSpacing.sm),
                    Row(
                      children: [
                        Expanded(
                          child: TechHubTextField(
                            controller: _customWController,
                            label:
                                'Width (${state.config.effectiveUnit.shortLabel})',
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: TechHubTextField(
                            controller: _customHController,
                            label:
                                'Height (${state.config.effectiveUnit.shortLabel})',
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () {
                          final w = double.tryParse(_customWController.text);
                          final h = double.tryParse(_customHController.text);
                          if (w == null || h == null || w <= 0 || h <= 0) {
                            _showSnack(
                              'Enter positive width and height values.',
                              isError: true,
                            );
                            return;
                          }
                          controller.setCustomSize(width: w, height: h);
                        },
                        child: const Text('Apply size'),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            _StepNavRow(
              onBack: controller.previousStep,
              nextLabel: 'Next: Adjust portrait',
              onNext: controller.nextStep,
            ),
          ],
        );

      case PassportStep.adjustPortrait:
        final imgFile = state.selectedImage!;
        final meta = imgFile.metadata!;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            InteractiveCropCanvas(
              filePath: imgFile.filePath,
              imageWidth: meta.width,
              imageHeight: meta.height,
              config: ImageCropConfig(cropRect: state.config.cropRect),
              onCropRectChanged: controller.updateCropRect,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Manual alignment (no automatic face detection plugin is bundled). Drag corners or move the frame to center the portrait.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.textSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Wrap(
              spacing: AppSpacing.xs,
              children: [
                ActionChip(
                  avatar: const Icon(
                    Icons.center_focus_strong_rounded,
                    size: 18,
                  ),
                  label: const Text('Center portrait'),
                  onPressed: controller.centerPortrait,
                ),
                ActionChip(
                  avatar: const Icon(Icons.restore_rounded, size: 18),
                  label: const Text('Reset positioning'),
                  onPressed: controller.resetPositioning,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            _StepNavRow(
              onBack: controller.previousStep,
              nextLabel: 'Next: Background',
              onNext: controller.nextStep,
            ),
          ],
        );

      case PassportStep.selectBackground:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TechHubCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Background color', style: theme.textTheme.titleMedium),
                  if (!state.isBgRemovalAvailable) ...[
                    const SizedBox(height: AppSpacing.xs),
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.sm),
                      decoration: BoxDecoration(
                        color: colors.accent.withValues(alpha: 0.12),
                        borderRadius: AppRadii.input,
                        border: Border.all(
                          color: colors.accent.withValues(alpha: 0.4),
                        ),
                      ),
                      child: Text(
                        'Automatic background removal is unavailable in this build (no verified on-device segmentation model bundled). Keep original background continues to work with full cropping, resizing, and sheet generation.',
                        style: theme.textTheme.bodySmall,
                      ),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.sm),
                  Wrap(
                    spacing: AppSpacing.xs,
                    runSpacing: AppSpacing.xs,
                    children: [
                      for (final opt in PassportBackgroundOption.values)
                        ChoiceChip(
                          label: Text(opt.label),
                          selected: state.config.backgroundOption == opt,
                          onSelected:
                              opt.requiresBackgroundRemoval &&
                                  !state.isBgRemovalAvailable
                              ? null
                              : (_) => controller.setBackgroundOption(opt),
                        ),
                    ],
                  ),
                  if (state.isBgRemovalAvailable &&
                      state.config.backgroundOption ==
                          PassportBackgroundOption.custom) ...[
                    const SizedBox(height: AppSpacing.sm),
                    Wrap(
                      spacing: AppSpacing.xs,
                      children: [
                        for (final c in PassportPhotoConfig.customColorSwatches)
                          InkWell(
                            onTap: () => controller.setCustomBackgroundColor(c),
                            borderRadius: BorderRadius.circular(999),
                            child: Container(
                              width: 30,
                              height: 30,
                              decoration: BoxDecoration(
                                color: c,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: state.config.customBackgroundColor == c
                                      ? theme.colorScheme.primary
                                      : colors.border,
                                  width: state.config.customBackgroundColor == c
                                      ? 3
                                      : 1.2,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            _StepNavRow(
              onBack: controller.previousStep,
              nextLabel: 'Next: DPI & quality',
              onNext: controller.nextStep,
            ),
          ],
        );

      case PassportStep.selectDpi:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TechHubCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'DPI & export format',
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Wrap(
                    spacing: AppSpacing.xs,
                    children: [
                      for (final d in PassportPhotoConfig.dpiPresets)
                        ChoiceChip(
                          label: Text('$d DPI'),
                          selected: state.config.dpi == d,
                          onSelected: (_) {
                            _customDpiController.text = d.toString();
                            controller.setDpi(d);
                          },
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: TechHubTextField(
                          controller: _customDpiController,
                          label: 'Custom DPI (72–1200)',
                          keyboardType: TextInputType.number,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      FilledButton(
                        onPressed: () {
                          final val = int.tryParse(
                            _customDpiController.text.trim(),
                          );
                          if (val == null ||
                              val < PassportPhotoConfig.minDpi ||
                              val > PassportPhotoConfig.maxDpi) {
                            _showSnack(
                              'Enter a DPI between 72 and 1200.',
                              isError: true,
                            );
                            return;
                          }
                          controller.setDpi(val);
                        },
                        child: const Text('Set'),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _InfoRow(
                    label: 'Physical size',
                    value:
                        '${state.config.effectivePhysicalWidth} × ${state.config.effectivePhysicalHeight} ${state.config.effectiveUnit.shortLabel}',
                  ),
                  _InfoRow(
                    label: 'Calculated pixels',
                    value: '${px.widthPx} × ${px.heightPx} px',
                  ),
                  _InfoRow(
                    label: 'Selected DPI',
                    value: '${state.config.dpi} DPI',
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'Note: Pixels are calculated from physical size and DPI (mm × DPI / 25.4 or in × DPI). Embedded DPI metadata is not written by this encoder.',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  ImageFormatSelector(
                    label: 'Format',
                    selectedFormat: state.config.outputFormat,
                    availableFormats:
                        PassportPhotoConfig.supportedExportFormats,
                    onSelected: controller.setOutputFormat,
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: TechHubSecondaryButton(
                    label: 'Back',
                    svgIcon: AppIcons.back,
                    isExpanded: true,
                    onPressed: controller.previousStep,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  flex: 2,
                  child: TechHubPrimaryButton(
                    label: 'Generate preview',
                    svgIcon: AppIcons.passportPhoto,
                    isLoading: state.isBusy,
                    isExpanded: true,
                    onPressed: state.isBusy
                        ? null
                        : () => controller.generateSinglePhoto(
                            toolName: widget.toolName,
                          ),
                  ),
                ),
              ],
            ),
          ],
        );

      case PassportStep.preview:
        final single = state.singleResult;
        if (single == null || !single.isSuccess || single.outputFile == null) {
          return TechHubPrimaryButton(
            label: 'Generate passport photo',
            svgIcon: AppIcons.passportPhoto,
            isLoading: state.isBusy,
            isExpanded: true,
            onPressed: state.isBusy
                ? null
                : () =>
                      controller.generateSinglePhoto(toolName: widget.toolName),
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ImagePreviewCard(
              filePath: single.outputFile!.filePath,
              badgeText: '${px.widthPx} × ${px.heightPx} px',
              caption:
                  '${single.outputFile!.fileName} • ${ImageFileSizeFormatter.formatBytes(single.outputSizeBytes ?? 0)}',
              height: 240,
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: TechHubSecondaryButton(
                    label: 'Save single',
                    svgIcon: AppIcons.download,
                    isExpanded: true,
                    onPressed: state.isExporting
                        ? null
                        : () => controller.saveFile(
                            single.outputFile!.filePath,
                            single.outputFile!.fileName,
                          ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: TechHubPrimaryButton(
                    label: 'Create printable sheet',
                    svgIcon: AppIcons.forward,
                    isExpanded: true,
                    onPressed: controller.nextStep,
                  ),
                ),
              ],
            ),
          ],
        );

      case PassportStep.sheet:
        final layout = state.config.sheetConfig.computeLayout(
          photoWidthPx: px.widthPx,
          photoHeightPx: px.heightPx,
          dpi: state.config.dpi,
        );
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SheetLayoutPreview(
              layout: layout,
              drawCutGuides: state.config.sheetConfig.drawCutGuides,
            ),
            const SizedBox(height: AppSpacing.md),
            TechHubCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Printable sheet', style: theme.textTheme.titleMedium),
                  const SizedBox(height: AppSpacing.xs),
                  Wrap(
                    spacing: AppSpacing.xs,
                    children: [
                      for (final sp in PrintableSheetPreset.values)
                        ChoiceChip(
                          label: Text(sp.label),
                          selected: state.config.sheetConfig.preset == sp,
                          onSelected: (_) => controller.updateSheetConfig(
                            state.config.sheetConfig.copyWith(preset: sp),
                          ),
                        ),
                    ],
                  ),
                  if (state.config.sheetConfig.preset ==
                      PrintableSheetPreset.custom) ...[
                    const SizedBox(height: AppSpacing.sm),
                    Row(
                      children: [
                        Expanded(
                          child: TechHubTextField(
                            controller: _sheetWController,
                            label: 'Sheet W (mm)',
                            keyboardType: TextInputType.number,
                            onChanged: (v) {
                              final w = double.tryParse(v);
                              if (w != null && w > 0) {
                                controller.updateSheetConfig(
                                  state.config.sheetConfig.copyWith(
                                    customWidthMm: w,
                                  ),
                                );
                              }
                            },
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: TechHubTextField(
                            controller: _sheetHController,
                            label: 'Sheet H (mm)',
                            keyboardType: TextInputType.number,
                            onChanged: (v) {
                              final h = double.tryParse(v);
                              if (h != null && h > 0) {
                                controller.updateSheetConfig(
                                  state.config.sheetConfig.copyWith(
                                    customHeightMm: h,
                                  ),
                                );
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: AppSpacing.sm),
                  _InfoRow(
                    label: 'Max capacity',
                    value:
                        '${layout.maxCapacity} photos (${layout.columns} × ${layout.rows})',
                  ),
                  Slider.adaptive(
                    value: state.config.sheetConfig.requestedCopies
                        .clamp(
                          1,
                          layout.maxCapacity > 0 ? layout.maxCapacity : 1,
                        )
                        .toDouble(),
                    min: 1,
                    max: (layout.maxCapacity > 0 ? layout.maxCapacity : 1)
                        .toDouble(),
                    divisions: (layout.maxCapacity > 1
                        ? layout.maxCapacity - 1
                        : 1),
                    label: '${layout.placedCount} copies',
                    onChanged: layout.maxCapacity > 0
                        ? (v) => controller.updateSheetConfig(
                            state.config.sheetConfig.copyWith(
                              requestedCopies: v.round(),
                            ),
                          )
                        : null,
                  ),
                  SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    value: state.config.sheetConfig.drawCutGuides,
                    title: const Text('Draw cut guides'),
                    onChanged: (v) => controller.updateSheetConfig(
                      state.config.sheetConfig.copyWith(drawCutGuides: v),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: TechHubSecondaryButton(
                    label: 'Back',
                    svgIcon: AppIcons.back,
                    isExpanded: true,
                    onPressed: controller.previousStep,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  flex: 2,
                  child: TechHubPrimaryButton(
                    label: 'Build sheet',
                    svgIcon: AppIcons.save,
                    isLoading: state.isBusy,
                    isExpanded: true,
                    onPressed: state.isBusy || !layout.isValid
                        ? null
                        : () => controller.generatePrintableSheet(
                            toolName: widget.toolName,
                          ),
                  ),
                ),
              ],
            ),
          ],
        );

      case PassportStep.export:
        final activeResult = state.sheetResult ?? state.singleResult;
        final outFile = activeResult?.outputFile;
        if (outFile == null) {
          return const ImageEmptyState(
            title: 'Nothing generated yet',
            subtitle: 'Complete previous steps to generate a photo or sheet.',
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ImagePreviewCard(
              filePath: outFile.filePath,
              badgeText: state.sheetResult != null
                  ? 'Printable sheet'
                  : 'Single photo',
              caption:
                  '${outFile.fileName} • ${ImageFileSizeFormatter.formatBytes(activeResult!.outputSizeBytes ?? 0)}',
              height: 260,
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: TechHubPrimaryButton(
                    label: 'Save to gallery',
                    svgIcon: AppIcons.download,
                    isLoading: state.isExporting,
                    isExpanded: true,
                    onPressed: state.isExporting
                        ? null
                        : () => controller.saveFile(
                            outFile.filePath,
                            outFile.fileName,
                          ),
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
                        : () => controller.shareFile(
                            outFile.filePath,
                            outFile.fileName,
                          ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            TechHubSecondaryButton(
              label: 'Create another',
              svgIcon: AppIcons.refresh,
              isExpanded: true,
              onPressed: controller.resetAll,
            ),
          ],
        );
    }
  }
}

class _StepNavRow extends StatelessWidget {
  const _StepNavRow({
    required this.onBack,
    required this.nextLabel,
    required this.onNext,
  });

  final VoidCallback onBack;
  final String nextLabel;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: TechHubSecondaryButton(
            label: 'Back',
            svgIcon: AppIcons.back,
            isExpanded: true,
            onPressed: onBack,
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          flex: 2,
          child: TechHubPrimaryButton(
            label: nextLabel,
            svgIcon: AppIcons.forward,
            isExpanded: true,
            onPressed: onNext,
          ),
        ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.techHubColors;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: colors.textSecondary,
            ),
          ),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: theme.textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:techhub_app/core/constants/app_radii.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/theme/app_colors.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/features/tools/data/executors/image_compress_executor.dart';
import 'package:techhub_app/features/tools/data/image_export_service.dart';
import 'package:techhub_app/features/tools/domain/tool_execution_result.dart';
import 'package:techhub_app/features/tools/domain/tool_input.dart';
import 'package:techhub_app/features/tools/presentation/controllers/tool_execution_controllers.dart';
import 'package:techhub_app/features/tools/presentation/controllers/tools_providers.dart';
import 'package:techhub_app/features/tools/presentation/widgets/tool_common_widgets.dart';
import 'package:techhub_app/l10n/generated/app_localizations.dart';
import 'package:techhub_app/techhub_icons/app_icons.dart';
import 'package:techhub_app/techhub_icons/techhub_icon.dart';

typedef ImageFilePickResult = ({String path, String name});
typedef PickImageFileCallback = Future<ImageFilePickResult?> Function();
typedef PickMultipleImageFilesCallback =
    Future<List<ImageFilePickResult>> Function();

/// Overridable single-file picker provider enabling deterministic widget tests.
final imageFilePickerProvider = Provider<PickImageFileCallback>((ref) {
  return () async {
    final files = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['jpg', 'jpeg', 'png', 'webp'],
    );
    final file = files.firstOrNull;
    final path = file?.path;
    if (path == null || path.isEmpty || file == null) {
      return null;
    }
    return (path: path, name: file.name);
  };
});

/// Overridable multi-file picker provider enabling batch compression & tests.
final imageMultiFilePickerProvider = Provider<PickMultipleImageFilesCallback>((
  ref,
) {
  return () async {
    final files = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['jpg', 'jpeg', 'png', 'webp'],
    );
    return files
        .where((f) => f.path != null && f.path!.isNotEmpty)
        .map((f) => (path: f.path!, name: f.name))
        .toList(growable: false);
  };
});

class _SelectedSourceItem {
  const _SelectedSourceItem({
    required this.path,
    required this.name,
    this.info,
  });

  final String path;
  final String name;
  final InspectedImageInfo? info;

  _SelectedSourceItem copyWith({InspectedImageInfo? info}) =>
      _SelectedSourceItem(path: path, name: name, info: info ?? this.info);
}

/// Interactive UI for the offline `image-compress` tool supporting
/// single & batch selection, format-aware presets, JPG/PNG/WebP conversion,
/// transparency protection, resize by % or W×H with aspect lock, target KB,
/// EXIF metadata stripping, before/after preview, MediaStore gallery save, and share.
class ImageCompressWorkspace extends ConsumerStatefulWidget {
  const ImageCompressWorkspace({super.key, required this.toolName});

  final String toolName;

  @override
  ConsumerState<ImageCompressWorkspace> createState() =>
      _ImageCompressWorkspaceState();
}

class _ImageCompressWorkspaceState
    extends ConsumerState<ImageCompressWorkspace> {
  final TextEditingController _widthController = TextEditingController();
  final TextEditingController _heightController = TextEditingController();
  final TextEditingController _customTargetKbController =
      TextEditingController();

  List<_SelectedSourceItem> _selectedItems = const [];
  ImageCompressionPreset _preset = ImageCompressionPreset.balanced;
  int _quality = 75;
  ImageOutputFormat _outputFormat = ImageOutputFormat.keepOriginal;
  ImageResizeMode _resizeMode = ImageResizeMode.original;
  int _scalePercent = 75;
  bool _maintainAspectRatio = true;
  int? _targetSizeKb;
  bool _customTargetSelected = false;
  bool _stripMetadata = true;
  bool _showBeforePreview = false;
  String? _pickerError;

  @override
  void dispose() {
    _widthController.dispose();
    _heightController.dispose();
    _customTargetKbController.dispose();
    super.dispose();
  }

  Future<void> _pickSingleFile() async {
    setState(() => _pickerError = null);
    try {
      final picked = await ref.read(imageFilePickerProvider)();
      if (!mounted || picked == null) return;
      await ref.read(imageBatchControllerProvider.notifier).reset();
      await ref.read(imageCompressControllerProvider.notifier).reset();
      setState(() {
        _selectedItems = [
          _SelectedSourceItem(path: picked.path, name: picked.name),
        ];
        _showBeforePreview = false;
      });
      await _inspectSelectedSources();
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _pickerError = AppLocalizations.of(context).validationMissingFile;
      });
    }
  }

  Future<void> _pickMultipleFiles() async {
    setState(() => _pickerError = null);
    try {
      final pickedList = await ref.read(imageMultiFilePickerProvider)();
      if (!mounted || pickedList.isEmpty) return;
      await ref.read(imageBatchControllerProvider.notifier).reset();
      await ref.read(imageCompressControllerProvider.notifier).reset();
      setState(() {
        _selectedItems = pickedList
            .map((p) => _SelectedSourceItem(path: p.path, name: p.name))
            .toList(growable: false);
        _showBeforePreview = false;
      });
      await _inspectSelectedSources();
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _pickerError = AppLocalizations.of(context).validationMissingFile;
      });
    }
  }

  Future<void> _inspectSelectedSources() async {
    final executor = ref.read(imageCompressExecutorProvider);
    final updated = <_SelectedSourceItem>[];
    for (final item in _selectedItems) {
      final info = await executor.inspectImageFile(
        filePath: item.path,
        fileName: item.name,
      );
      if (!mounted) return;
      updated.add(item.copyWith(info: info));
    }
    if (!mounted) return;
    setState(() {
      _selectedItems = List.unmodifiable(updated);
      if (_selectedItems.length == 1 && _selectedItems.first.info != null) {
        final info = _selectedItems.first.info!;
        if (_widthController.text.isEmpty) {
          _widthController.text = info.width.toString();
        }
        if (_heightController.text.isEmpty) {
          _heightController.text = info.height.toString();
        }
        _syncQualityForPreset();
      }
    });
  }

  void _syncQualityForPreset() {
    if (_preset == ImageCompressionPreset.custom) return;
    final firstName = _selectedItems.isNotEmpty
        ? _selectedItems.first.name
        : 'a.jpg';
    final dot = firstName.lastIndexOf('.');
    final ext = dot >= 0 && dot < firstName.length - 1
        ? firstName.substring(dot + 1).toLowerCase()
        : 'jpg';
    _quality = ImageCompressExecutor.recommendedQualityForPreset(
      preset: _preset,
      outputFormat: _outputFormat,
      sourceExtension: ext,
      customQuality: _quality,
    );
  }

  void _onWidthEdited(String raw) {
    if (!_maintainAspectRatio) return;
    final info = _selectedItems.length == 1 ? _selectedItems.first.info : null;
    if (info == null || info.width <= 0 || info.height <= 0) return;
    final w = int.tryParse(raw.trim());
    if (w != null && w > 0) {
      final computedH = ((w * info.height) / info.width).round().clamp(
        1,
        10000,
      );
      _heightController.text = computedH.toString();
    }
  }

  int? _resolveTargetKb() {
    if (!_customTargetSelected) return _targetSizeKb;
    final raw = _customTargetKbController.text.trim();
    if (raw.isEmpty) return null;
    return int.tryParse(raw) ?? -1;
  }

  Future<void> _compress() async {
    final targetKb = _resolveTargetKb();
    final targetW = _resizeMode == ImageResizeMode.customDimensions
        ? (int.tryParse(_widthController.text.trim()) ?? -1)
        : null;
    final targetH = _resizeMode == ImageResizeMode.customDimensions
        ? (int.tryParse(_heightController.text.trim()) ?? -1)
        : null;

    if (_selectedItems.length <= 1) {
      final first = _selectedItems.firstOrNull;
      await ref.read(imageBatchControllerProvider.notifier).reset();
      await ref
          .read(imageCompressControllerProvider.notifier)
          .compress(
            filePath: first?.path ?? '',
            fileName: first?.name ?? '',
            quality: _quality,
            preset: _preset,
            outputFormat: _outputFormat,
            resizeMode: _resizeMode,
            scalePercent: _scalePercent,
            targetWidth: targetW,
            targetHeight: targetH,
            maintainAspectRatio: _maintainAspectRatio,
            targetSizeKb: targetKb,
            stripMetadata: _stripMetadata,
            toolName: widget.toolName,
          );
      if (mounted) {
        setState(() => _showBeforePreview = false);
      }
      return;
    }

    await ref.read(imageCompressControllerProvider.notifier).reset();
    final inputs = _selectedItems
        .map(
          (item) => ImageCompressInput(
            filePath: item.path,
            fileName: item.name,
            quality: _quality,
            maxWidth: null,
            preset: _preset,
            outputFormat: _outputFormat,
            resizeMode: _resizeMode,
            scalePercent: _scalePercent,
            targetWidth: targetW,
            targetHeight: targetH,
            maintainAspectRatio: _maintainAspectRatio,
            targetSizeKb: targetKb,
            stripMetadata: _stripMetadata,
          ),
        )
        .toList(growable: false);

    await ref
        .read(imageBatchControllerProvider.notifier)
        .compressBatch(items: inputs, toolName: widget.toolName);
  }

  Future<void> _reset() async {
    _widthController.clear();
    _heightController.clear();
    _customTargetKbController.clear();
    setState(() {
      _selectedItems = const [];
      _preset = ImageCompressionPreset.balanced;
      _quality = 75;
      _outputFormat = ImageOutputFormat.keepOriginal;
      _resizeMode = ImageResizeMode.original;
      _scalePercent = 75;
      _maintainAspectRatio = true;
      _targetSizeKb = null;
      _customTargetSelected = false;
      _stripMetadata = true;
      _showBeforePreview = false;
      _pickerError = null;
    });
    await ref.read(imageCompressControllerProvider.notifier).reset();
    await ref.read(imageBatchControllerProvider.notifier).reset();
  }

  Future<void> _saveToDevice(ImageCompressOutput output) async {
    final result = await ref
        .read(imageExportControllerProvider.notifier)
        .saveToDevice(output);
    if (!mounted || result == null) return;

    final l10n = AppLocalizations.of(context);
    final colors = context.techHubColors;
    final theme = Theme.of(context);

    switch (result) {
      case ImageSaveSuccess():
        _showFeedback(
          l10n.imageSavedSuccess,
          backgroundColor: colors.success,
          textColor: theme.colorScheme.onPrimary,
        );
      case ImageSaveFailure(:final type):
        final message = switch (type) {
          ImageSaveErrorType.missingFile => l10n.validationMissingFile,
          ImageSaveErrorType.permissionDenied => l10n.imageSavePermissionDenied,
          ImageSaveErrorType.notEnoughSpace => l10n.imageSaveNotEnoughSpace,
          ImageSaveErrorType.unsupportedFormat =>
            l10n.validationInvalidFileType,
          ImageSaveErrorType.saveFailed => l10n.imageSaveFailed,
        };
        _showFeedback(
          message,
          backgroundColor: theme.colorScheme.error,
          textColor: theme.colorScheme.onError,
        );
    }
  }

  Future<void> _saveAllBatch(List<ImageCompressOutput> outputs) async {
    final res = await ref
        .read(imageExportControllerProvider.notifier)
        .saveBatchToDevice(outputs);
    if (!mounted) return;
    final l10n = AppLocalizations.of(context);
    final colors = context.techHubColors;
    final theme = Theme.of(context);
    _showFeedback(
      l10n.imageBatchSavedSummary(res.saved, res.failed),
      backgroundColor: res.failed == 0 ? colors.success : null,
      textColor: res.failed == 0 ? theme.colorScheme.onPrimary : null,
    );
  }

  Future<void> _shareCompressed(ImageCompressOutput output) async {
    final l10n = AppLocalizations.of(context);
    final result = await ref
        .read(imageExportControllerProvider.notifier)
        .shareCompressed(output, text: output.outputFileName);
    if (!mounted || result == null) return;

    final theme = Theme.of(context);
    switch (result) {
      case ImageShareSuccess():
        break;
      case ImageShareCancelled():
        _showFeedback(l10n.imageShareCancelled);
      case ImageShareFailure():
        _showFeedback(
          l10n.imageShareFailed,
          backgroundColor: theme.colorScheme.error,
          textColor: theme.colorScheme.onError,
        );
    }
  }

  void _showFeedback(
    String message, {
    Color? backgroundColor,
    Color? textColor,
  }) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          backgroundColor: backgroundColor,
          content: Text(
            message,
            style: textColor == null ? null : TextStyle(color: textColor),
          ),
        ),
      );
  }

  String _formatBytes(int bytes) {
    final kb = bytes / 1024;
    if (kb >= 1024) {
      return '${(kb / 1024).toStringAsFixed(2)} MB';
    }
    return '${kb.toStringAsFixed(1)} KB';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = context.techHubColors;
    final runState = ref.watch(imageCompressControllerProvider);
    final batchState = ref.watch(imageBatchControllerProvider);
    final exportState = ref.watch(imageExportControllerProvider);
    final output = runState.output;
    final isProcessing = runState.isRunning || batchState.isRunning;

    final errorMessage =
        _pickerError ??
        (runState.errorCode != null
            ? ToolValidationMessageMapper.resolve(runState.errorCode!, l10n)
            : null);

    final singleSelected = _selectedItems.length == 1
        ? _selectedItems.first
        : null;
    final showTransparencyWarning =
        _outputFormat == ImageOutputFormat.jpg &&
        _selectedItems.any((i) => i.info?.hasAlpha == true);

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
                AppIcons.privacy,
                size: 18,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  l10n.imageTempNotice,
                  style: theme.textTheme.bodySmall,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        if (errorMessage != null) ...[
          ToolInlineError(message: errorMessage),
          const SizedBox(height: AppSpacing.md),
        ],
        TechHubCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: TechHubSecondaryButton(
                      label: l10n.pickImageAction,
                      icon: Icons.photo_library_outlined,
                      svgIcon: AppIcons.images,
                      isExpanded: true,
                      onPressed: isProcessing ? null : _pickSingleFile,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: TechHubSecondaryButton(
                      label: l10n.pickImagesAction,
                      svgIcon: AppIcons.images,
                      isExpanded: true,
                      onPressed: isProcessing ? null : _pickMultipleFiles,
                    ),
                  ),
                ],
              ),
              if (singleSelected != null) ...[
                const SizedBox(height: AppSpacing.sm),
                ToolMetricRow(
                  label: l10n.selectedFileLabel,
                  value: singleSelected.name,
                ),
                if (singleSelected.info != null)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.xxs),
                    child: Text(
                      '${singleSelected.info!.width} × ${singleSelected.info!.height} px • '
                      '${singleSelected.info!.formatLabel} • '
                      '${_formatBytes(singleSelected.info!.originalBytes)}',
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
              ] else if (_selectedItems.length > 1) ...[
                const SizedBox(height: AppSpacing.sm),
                Text(
                  l10n.selectedImagesCountLabel(_selectedItems.length),
                  style: theme.textTheme.titleSmall,
                ),
              ],
              const SizedBox(height: AppSpacing.md),
              Text(
                l10n.imagePresetLabel,
                style: theme.textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: [
                  for (final entry in [
                    (ImageCompressionPreset.lowSize, l10n.imagePresetLowSize),
                    (ImageCompressionPreset.balanced, l10n.imagePresetBalanced),
                    (
                      ImageCompressionPreset.highQuality,
                      l10n.imagePresetHighQuality,
                    ),
                    (ImageCompressionPreset.custom, l10n.imagePresetCustom),
                  ])
                    ChoiceChip(
                      label: Text(entry.$2),
                      selected: _preset == entry.$1,
                      onSelected: isProcessing
                          ? null
                          : (_) => setState(() {
                              _preset = entry.$1;
                              _syncQualityForPreset();
                            }),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    l10n.compressionQualityLabel,
                    style: theme.textTheme.bodyMedium,
                  ),
                  Text('$_quality%', style: theme.textTheme.titleMedium),
                ],
              ),
              Slider.adaptive(
                value: _quality.toDouble(),
                min: 10,
                max: 95,
                divisions: 17,
                label: '$_quality%',
                onChanged: isProcessing
                    ? null
                    : (v) => setState(() {
                        _preset = ImageCompressionPreset.custom;
                        _quality = v.round();
                      }),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                l10n.imageOutputFormatLabel,
                style: theme.textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: [
                  for (final entry in [
                    (ImageOutputFormat.keepOriginal, l10n.imageFormatOriginal),
                    (ImageOutputFormat.jpg, 'JPG'),
                    (ImageOutputFormat.png, 'PNG'),
                    (ImageOutputFormat.webp, 'WebP'),
                  ])
                    ChoiceChip(
                      label: Text(entry.$2),
                      selected: _outputFormat == entry.$1,
                      onSelected: isProcessing
                          ? null
                          : (_) => setState(() {
                              _outputFormat = entry.$1;
                              _syncQualityForPreset();
                            }),
                    ),
                ],
              ),
              if (showTransparencyWarning) ...[
                const SizedBox(height: AppSpacing.xs),
                Text(
                  l10n.imageTransparencyNotice,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.accent,
                  ),
                ),
              ],
              ExpansionTile(
                tilePadding: EdgeInsets.zero,
                childrenPadding: const EdgeInsets.only(bottom: AppSpacing.sm),
                title: Text(
                  l10n.toolAdvancedOptionsTitle,
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      l10n.imageResizeModeLabel,
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Wrap(
                    spacing: AppSpacing.xs,
                    runSpacing: AppSpacing.xs,
                    children: [
                      ChoiceChip(
                        label: Text(l10n.imageResizeOriginal),
                        selected: _resizeMode == ImageResizeMode.original,
                        onSelected: (_) => setState(
                          () => _resizeMode = ImageResizeMode.original,
                        ),
                      ),
                      ChoiceChip(
                        label: Text(l10n.imageResizePercent),
                        selected: _resizeMode == ImageResizeMode.percentage,
                        onSelected: (_) => setState(
                          () => _resizeMode = ImageResizeMode.percentage,
                        ),
                      ),
                      ChoiceChip(
                        label: Text(l10n.imageResizeCustom),
                        selected:
                            _resizeMode == ImageResizeMode.customDimensions,
                        onSelected: (_) => setState(
                          () => _resizeMode = ImageResizeMode.customDimensions,
                        ),
                      ),
                    ],
                  ),
                  if (_resizeMode == ImageResizeMode.percentage) ...[
                    const SizedBox(height: AppSpacing.sm),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(l10n.imageScalePercentLabel),
                        Text('$_scalePercent%'),
                      ],
                    ),
                    Slider.adaptive(
                      value: _scalePercent.toDouble(),
                      min: 10,
                      max: 100,
                      divisions: 18,
                      label: '$_scalePercent%',
                      onChanged: isProcessing
                          ? null
                          : (v) => setState(() => _scalePercent = v.round()),
                    ),
                  ],
                  if (_resizeMode == ImageResizeMode.customDimensions) ...[
                    const SizedBox(height: AppSpacing.sm),
                    Row(
                      children: [
                        Expanded(
                          child: TechHubTextField(
                            controller: _widthController,
                            label: l10n.imageWidthLabel,
                            keyboardType: TextInputType.number,
                            onChanged: _onWidthEdited,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: TechHubTextField(
                            controller: _heightController,
                            label: l10n.imageHeightLabel,
                            keyboardType: TextInputType.number,
                          ),
                        ),
                      ],
                    ),
                    SwitchListTile.adaptive(
                      contentPadding: EdgeInsets.zero,
                      value: _maintainAspectRatio,
                      title: Text(l10n.imageAspectRatioLock),
                      onChanged: (v) =>
                          setState(() => _maintainAspectRatio = v),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.md),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      l10n.imageTargetSizeLabel,
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Wrap(
                    spacing: AppSpacing.xs,
                    runSpacing: AppSpacing.xs,
                    children: [
                      ChoiceChip(
                        label: Text(l10n.imageTargetAuto),
                        selected:
                            !_customTargetSelected && _targetSizeKb == null,
                        onSelected: (_) => setState(() {
                          _customTargetSelected = false;
                          _targetSizeKb = null;
                        }),
                      ),
                      for (final entry in const [
                        (100, '100 KB'),
                        (200, '200 KB'),
                        (500, '500 KB'),
                        (1024, '1 MB'),
                      ])
                        ChoiceChip(
                          label: Text(entry.$2),
                          selected:
                              !_customTargetSelected &&
                              _targetSizeKb == entry.$1,
                          onSelected: (_) => setState(() {
                            _customTargetSelected = false;
                            _targetSizeKb = entry.$1;
                          }),
                        ),
                      ChoiceChip(
                        label: Text(l10n.imagePresetCustom),
                        selected: _customTargetSelected,
                        onSelected: (_) =>
                            setState(() => _customTargetSelected = true),
                      ),
                    ],
                  ),
                  if (_customTargetSelected) ...[
                    const SizedBox(height: AppSpacing.sm),
                    TechHubTextField(
                      controller: _customTargetKbController,
                      label: l10n.imageTargetCustomKbLabel,
                      hintText: '250',
                      keyboardType: TextInputType.number,
                    ),
                  ],
                  const SizedBox(height: AppSpacing.xs),
                  SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    value: _stripMetadata,
                    title: Text(l10n.imageStripMetadataLabel),
                    subtitle: Text(l10n.imageStripMetadataSubtitle),
                    onChanged: (v) => setState(() => _stripMetadata = v),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              ToolActionButtons(
                primaryLabel: l10n.compressImageAction,
                primaryIcon: Icons.compress_rounded,
                primarySvgIcon: AppIcons.imageCompressor,
                isLoading: isProcessing,
                onPrimaryPressed: isProcessing ? null : _compress,
                onResetPressed: _reset,
              ),
            ],
          ),
        ),
        if (batchState.isRunning && batchState.totalCount > 1) ...[
          const SizedBox(height: AppSpacing.md),
          TechHubCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.imageBatchProgressLabel(
                    batchState.completedCount,
                    batchState.totalCount,
                  ),
                  style: theme.textTheme.titleSmall,
                ),
                const SizedBox(height: AppSpacing.sm),
                LinearProgressIndicator(
                  value: batchState.totalCount > 0
                      ? batchState.completedCount / batchState.totalCount
                      : null,
                ),
                const SizedBox(height: AppSpacing.sm),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () => ref
                        .read(imageBatchControllerProvider.notifier)
                        .cancel(),
                    child: Text(l10n.imageCancelBatchAction),
                  ),
                ),
              ],
            ),
          ),
        ],
        if (output != null) ...[
          const SizedBox(height: AppSpacing.md),
          TechHubCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.resultLabel,
                        style: theme.textTheme.titleMedium,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.xs,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: colors.surfaceVariant,
                        borderRadius: AppRadii.chip,
                      ),
                      child: Text(
                        output.formatLabel,
                        style: theme.textTheme.labelSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    ),
                  ],
                ),
                const Divider(),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        _showBeforePreview
                            ? l10n.imageOriginalPreviewLabel
                            : l10n.compressedPreviewLabel,
                        style: theme.textTheme.labelMedium,
                      ),
                    ),
                    if (singleSelected != null)
                      Wrap(
                        spacing: 6,
                        children: [
                          ChoiceChip(
                            label: Text(l10n.imageAfterPreviewLabel),
                            selected: !_showBeforePreview,
                            onSelected: (_) =>
                                setState(() => _showBeforePreview = false),
                          ),
                          ChoiceChip(
                            label: Text(l10n.imageOriginalPreviewLabel),
                            selected: _showBeforePreview,
                            onSelected: (_) =>
                                setState(() => _showBeforePreview = true),
                          ),
                        ],
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Container(
                  constraints: const BoxConstraints(
                    minHeight: 140,
                    maxHeight: 220,
                  ),
                  decoration: BoxDecoration(
                    color: colors.surfaceVariant,
                    borderRadius: AppRadii.card,
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Image.file(
                    File(
                      _showBeforePreview && singleSelected != null
                          ? singleSelected.path
                          : output.outputFilePath,
                    ),
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) => Center(
                      child: Icon(
                        Icons.broken_image_outlined,
                        size: 40,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
                if (output.note != null) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    output.note!,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.accent,
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.md),
                ToolMetricRow(
                  label: l10n.originalSizeLabel,
                  value: _formatBytes(output.originalBytes),
                ),
                ToolMetricRow(
                  label: l10n.compressedSizeLabel,
                  value: _formatBytes(output.compressedBytes),
                  highlight: true,
                ),
                ToolMetricRow(
                  label: l10n.spaceSavedLabel,
                  value:
                      '${output.savingsPercent.toStringAsFixed(1)}% (${_formatBytes(output.savedBytes.abs())})',
                ),
                ToolMetricRow(
                  label: l10n.imageDimensionLabel,
                  value:
                      '${output.width} × ${output.height} (${output.formatLabel})',
                ),
                const SizedBox(height: AppSpacing.md),
                TechHubPrimaryButton(
                  label: exportState.isSaving
                      ? l10n.savingToDeviceLabel
                      : l10n.saveToDeviceAction,
                  icon: Icons.download_rounded,
                  svgIcon: AppIcons.download,
                  isLoading: exportState.isSaving,
                  isExpanded: true,
                  onPressed: exportState.isSaving
                      ? null
                      : () => _saveToDevice(output),
                ),
                const SizedBox(height: AppSpacing.sm),
                TechHubSecondaryButton(
                  label: l10n.shareImageAction,
                  icon: Icons.share_outlined,
                  svgIcon: AppIcons.share,
                  isExpanded: true,
                  onPressed: exportState.isSharing
                      ? null
                      : () => _shareCompressed(output),
                ),
                const SizedBox(height: AppSpacing.xs),
                Center(
                  child: TextButton.icon(
                    onPressed: (isProcessing || exportState.isSaving)
                        ? null
                        : _reset,
                    icon: const TechHubIcon(AppIcons.refresh, size: 18),
                    label: Text(l10n.compressAnotherImageAction),
                  ),
                ),
              ],
            ),
          ),
        ],
        if (batchState.results.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.md),
          TechHubCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.resultLabel,
                        style: theme.textTheme.titleMedium,
                      ),
                    ),
                    if (batchState.results.any((r) => r.isSuccess))
                      FilledButton.icon(
                        onPressed: exportState.isSaving
                            ? null
                            : () => _saveAllBatch(
                                batchState.results
                                    .where((r) => r.output != null)
                                    .map((r) => r.output!)
                                    .toList(growable: false),
                              ),
                        icon: const TechHubIcon(AppIcons.download, size: 16),
                        label: Text(
                          l10n.imageSaveAllAction(
                            batchState.results.where((r) => r.isSuccess).length,
                          ),
                        ),
                      ),
                  ],
                ),
                const Divider(),
                for (final item in batchState.results) ...[
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: item.isSuccess
                        ? Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.sourceName,
                                style: theme.textTheme.titleSmall,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${_formatBytes(item.output!.originalBytes)} → '
                                '${_formatBytes(item.output!.compressedBytes)} '
                                '(${item.output!.savingsPercent.toStringAsFixed(1)}%) • '
                                '${item.output!.width} × ${item.output!.height} ${item.output!.formatLabel}',
                                style: theme.textTheme.bodySmall,
                              ),
                              if (item.output!.note != null)
                                Text(
                                  item.output!.note!,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: colors.accent,
                                  ),
                                ),
                              Row(
                                children: [
                                  TextButton.icon(
                                    onPressed: exportState.isSaving
                                        ? null
                                        : () => _saveToDevice(item.output!),
                                    icon: const TechHubIcon(
                                      AppIcons.download,
                                      size: 16,
                                    ),
                                    label: Text(l10n.saveToDeviceAction),
                                  ),
                                  TextButton.icon(
                                    onPressed: exportState.isSharing
                                        ? null
                                        : () => _shareCompressed(item.output!),
                                    icon: const TechHubIcon(
                                      AppIcons.share,
                                      size: 16,
                                    ),
                                    label: Text(l10n.shareImageAction),
                                  ),
                                ],
                              ),
                            ],
                          )
                        : ToolInlineError(
                            message:
                                '${item.sourceName}: ${ToolValidationMessageMapper.resolve(item.errorCode!, l10n)}',
                          ),
                  ),
                  const Divider(height: 1),
                ],
                Center(
                  child: TextButton.icon(
                    onPressed: (isProcessing || exportState.isSaving)
                        ? null
                        : _reset,
                    icon: const TechHubIcon(AppIcons.refresh, size: 18),
                    label: Text(l10n.compressAnotherImageAction),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

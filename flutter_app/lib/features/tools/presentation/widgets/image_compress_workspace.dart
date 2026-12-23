import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:techhub_app/core/constants/app_radii.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/theme/app_colors.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/features/tools/data/image_export_service.dart';
import 'package:techhub_app/features/tools/domain/tool_execution_result.dart';
import 'package:techhub_app/features/tools/presentation/controllers/tool_execution_controllers.dart';
import 'package:techhub_app/features/tools/presentation/widgets/tool_common_widgets.dart';
import 'package:techhub_app/l10n/generated/app_localizations.dart';
import 'package:techhub_app/techhub_icons/app_icons.dart';
import 'package:techhub_app/techhub_icons/techhub_icon.dart';

typedef ImageFilePickResult = ({String path, String name});
typedef PickImageFileCallback = Future<ImageFilePickResult?> Function();

/// Overridable picker provider enabling deterministic file-selection widget tests.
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

/// Interactive UI for the offline `image-compress` tool.
class ImageCompressWorkspace extends ConsumerStatefulWidget {
  const ImageCompressWorkspace({super.key, required this.toolName});

  final String toolName;

  @override
  ConsumerState<ImageCompressWorkspace> createState() =>
      _ImageCompressWorkspaceState();
}

class _ImageCompressWorkspaceState
    extends ConsumerState<ImageCompressWorkspace> {
  String? _selectedPath;
  String? _selectedName;
  int _quality = 75;
  String? _pickerError;

  Future<void> _pickFile() async {
    setState(() => _pickerError = null);
    try {
      final picked = await ref.read(imageFilePickerProvider)();
      if (!mounted || picked == null) return;
      setState(() {
        _selectedPath = picked.path;
        _selectedName = picked.name;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _pickerError = AppLocalizations.of(context).validationMissingFile;
      });
    }
  }

  Future<void> _compress() async {
    await ref
        .read(imageCompressControllerProvider.notifier)
        .compress(
          filePath: _selectedPath ?? '',
          fileName: _selectedName ?? '',
          quality: _quality,
          toolName: widget.toolName,
        );
  }

  Future<void> _reset() async {
    setState(() {
      _selectedPath = null;
      _selectedName = null;
      _quality = 75;
      _pickerError = null;
    });
    await ref.read(imageCompressControllerProvider.notifier).reset();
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
    final exportState = ref.watch(imageExportControllerProvider);
    final output = runState.output;

    final errorMessage =
        _pickerError ??
        (runState.errorCode != null
            ? ToolValidationMessageMapper.resolve(runState.errorCode!, l10n)
            : null);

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
              TechHubSecondaryButton(
                label: l10n.pickImageAction,
                icon: Icons.photo_library_outlined,
                svgIcon: AppIcons.images,
                isExpanded: true,
                onPressed: runState.isRunning ? null : _pickFile,
              ),
              if (_selectedName != null) ...[
                const SizedBox(height: AppSpacing.sm),
                ToolMetricRow(
                  label: l10n.selectedFileLabel,
                  value: _selectedName!,
                ),
              ],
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
                onChanged: runState.isRunning
                    ? null
                    : (v) => setState(() => _quality = v.round()),
              ),
              const SizedBox(height: AppSpacing.md),
              ToolActionButtons(
                primaryLabel: l10n.compressImageAction,
                primaryIcon: Icons.compress_rounded,
                primarySvgIcon: AppIcons.imageCompressor,
                isLoading: runState.isRunning,
                onPrimaryPressed: runState.isRunning ? null : _compress,
                onResetPressed: _reset,
              ),
            ],
          ),
        ),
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

                // Compressed Image Preview
                Text(
                  l10n.compressedPreviewLabel,
                  style: theme.textTheme.labelMedium,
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
                    File(output.outputFilePath),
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
                const SizedBox(height: AppSpacing.md),

                // Size & Reduction Metrics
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
                  value: '${output.savingsPercent.toStringAsFixed(1)}%',
                ),
                ToolMetricRow(
                  label: l10n.imageDimensionLabel,
                  value:
                      '${output.width} × ${output.height} (${output.formatLabel})',
                ),
                const SizedBox(height: AppSpacing.md),

                // Primary Save to Device & Secondary Share Actions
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
                    onPressed: (runState.isRunning || exportState.isSaving)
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

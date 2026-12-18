import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/theme/app_colors.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/features/tools/presentation/controllers/tool_execution_controllers.dart';
import 'package:techhub_app/features/tools/presentation/widgets/tool_common_widgets.dart';
import 'package:techhub_app/l10n/generated/app_localizations.dart';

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
              Icon(
                Icons.shield_outlined,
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
                isLoading: runState.isRunning,
                onPrimaryPressed: runState.isRunning ? null : _compress,
                onResetPressed: _reset,
              ),
            ],
          ),
        ),
        if (output != null) ...[
          const SizedBox(height: AppSpacing.md),
          ToolResultCard(
            onCopy: () => copyToolResult(context, output.outputFilePath),
            onShare: () => SharePlus.instance.share(
              ShareParams(files: [XFile(output.outputFilePath)]),
            ),
            child: Column(
              children: [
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
              ],
            ),
          ),
        ],
      ],
    );
  }
}

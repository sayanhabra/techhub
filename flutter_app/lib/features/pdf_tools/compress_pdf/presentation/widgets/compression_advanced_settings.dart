import 'package:flutter/material.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/features/pdf_tools/compress_pdf/domain/models/compress_pdf_config.dart';
import 'package:techhub_app/features/pdf_tools/compress_pdf/domain/models/compression_preset.dart';

/// Expandable advanced compression settings for DPI, JPEG quality, image color,
/// metadata preservation, and custom output filename.
class CompressionAdvancedSettings extends StatefulWidget {
  const CompressionAdvancedSettings({
    super.key,
    required this.config,
    required this.isLocked,
    required this.onChanged,
  });

  final CompressPdfConfig config;
  final bool isLocked;
  final ValueChanged<CompressPdfConfig> onChanged;

  @override
  State<CompressionAdvancedSettings> createState() =>
      _CompressionAdvancedSettingsState();
}

class _CompressionAdvancedSettingsState
    extends State<CompressionAdvancedSettings> {
  late final TextEditingController _nameController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.config.outputFileName);
  }

  @override
  void didUpdateWidget(covariant CompressionAdvancedSettings oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.config.outputFileName != _nameController.text) {
      _nameController.text = widget.config.outputFileName;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cfg = widget.config;

    return TechHubCard(
      padding: EdgeInsets.zero,
      child: Theme(
        data: theme.copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.xxs,
          ),
          childrenPadding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            0,
            AppSpacing.md,
            AppSpacing.md,
          ),
          title: Text('Advanced Settings', style: theme.textTheme.titleMedium),
          subtitle: Text(
            '${cfg.targetDpi.label} • JPEG ${cfg.jpegQuality.label} • ${cfg.colorMode.label}',
            style: theme.textTheme.bodySmall,
          ),
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Target Image DPI',
                style: theme.textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Align(
              alignment: Alignment.centerLeft,
              child: Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: [
                  for (final dpi in PdfCompressDpiPreset.values)
                    ChoiceChip(
                      label: Text(dpi.label),
                      selected: cfg.targetDpi == dpi,
                      onSelected: widget.isLocked
                          ? null
                          : (_) =>
                                widget.onChanged(cfg.copyWith(targetDpi: dpi)),
                    ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'JPEG Recompression Quality',
                style: theme.textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Align(
              alignment: Alignment.centerLeft,
              child: Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: [
                  for (final q in PdfCompressJpegQuality.values)
                    ChoiceChip(
                      label: Text(q.label),
                      selected: cfg.jpegQuality == q,
                      onSelected: widget.isLocked
                          ? null
                          : (_) =>
                                widget.onChanged(cfg.copyWith(jpegQuality: q)),
                    ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Image Color Optimization',
                style: theme.textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Align(
              alignment: Alignment.centerLeft,
              child: Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: [
                  for (final mode in PdfCompressColorMode.values)
                    ChoiceChip(
                      label: Text(mode.label),
                      selected: cfg.colorMode == mode,
                      onSelected: widget.isLocked
                          ? null
                          : (_) =>
                                widget.onChanged(cfg.copyWith(colorMode: mode)),
                    ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              title: const Text('Preserve Document Metadata'),
              subtitle: const Text(
                'Turn off to strip document info tags and outlines via fresh assembly for extra byte reduction.',
              ),
              value: cfg.preserveMetadata,
              onChanged: widget.isLocked
                  ? null
                  : (val) =>
                        widget.onChanged(cfg.copyWith(preserveMetadata: val)),
            ),
            const SizedBox(height: AppSpacing.sm),
            TechHubTextField(
              controller: _nameController,
              label: 'Output Filename (optional)',
              hintText: 'TechHub_Compressed_YYYYMMDD_HHMMSS.pdf',
              onChanged: widget.isLocked
                  ? null
                  : (val) =>
                        widget.onChanged(cfg.copyWith(outputFileName: val)),
            ),
          ],
        ),
      ),
    );
  }
}

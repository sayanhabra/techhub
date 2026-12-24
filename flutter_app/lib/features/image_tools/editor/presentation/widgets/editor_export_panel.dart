import 'package:flutter/material.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/theme/app_colors.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/features/image_tools/domain/enums/image_format.dart';
import 'package:techhub_app/features/image_tools/editor/domain/models/image_edit_config.dart';
import 'package:techhub_app/features/image_tools/presentation/widgets/image_format_selector.dart';
import 'package:techhub_app/techhub_icons/app_icons.dart';

/// Export format, quality, metadata stripping, and export trigger panel.
class EditorExportPanel extends StatelessWidget {
  const EditorExportPanel({
    super.key,
    required this.config,
    required this.hasSourceAlpha,
    required this.onFormatSelected,
    required this.onQualityChanged,
    required this.onStripMetadataChanged,
    required this.onExport,
    this.isLocked = false,
  });

  final ImageEditConfig config;
  final bool hasSourceAlpha;
  final ValueChanged<ImageFormat> onFormatSelected;
  final ValueChanged<int> onQualityChanged;
  final ValueChanged<bool> onStripMetadataChanged;
  final VoidCallback onExport;
  final bool isLocked;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.techHubColors;
    final supportsLossy = ImageEditConfig.supportsLossyQuality(
      config.outputFormat,
    );

    return TechHubCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Export settings', style: theme.textTheme.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          ImageFormatSelector(
            label: 'Output format',
            selectedFormat: config.outputFormat,
            availableFormats: ImageEditConfig.supportedOutputFormats,
            showTransparencyWarning: hasSourceAlpha,
            isLocked: isLocked,
            onSelected: onFormatSelected,
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Quality (JPEG / WebP)',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: supportsLossy ? null : colors.textSecondary,
                ),
              ),
              Text(
                supportsLossy ? '${config.quality}%' : 'Lossless',
                style: theme.textTheme.titleSmall?.copyWith(
                  color: supportsLossy
                      ? theme.colorScheme.primary
                      : colors.textSecondary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          Slider.adaptive(
            value: config.quality.toDouble(),
            min: ImageEditConfig.minQuality.toDouble(),
            max: ImageEditConfig.maxQuality.toDouble(),
            divisions: 18,
            label: '${config.quality}%',
            onChanged: isLocked || !supportsLossy
                ? null
                : (v) => onQualityChanged(v.round()),
          ),
          SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            value: config.stripMetadata,
            title: Text(
              'Strip EXIF metadata',
              style: theme.textTheme.bodyMedium,
            ),
            subtitle: Text(
              'Removes camera/location tags after normalizing orientation.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.textSecondary,
              ),
            ),
            onChanged: isLocked ? null : onStripMetadataChanged,
          ),
          const SizedBox(height: AppSpacing.sm),
          TechHubPrimaryButton(
            label: 'Export full-resolution image',
            svgIcon: AppIcons.save,
            isLoading: isLocked,
            isExpanded: true,
            onPressed: isLocked ? null : onExport,
          ),
        ],
      ),
    );
  }
}

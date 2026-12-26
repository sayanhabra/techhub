import 'package:flutter/material.dart';
import 'package:techhub_app/core/constants/app_radii.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/theme/app_colors.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/features/image_tools/compressor/domain/models/image_compressor_config.dart';
import 'package:techhub_app/features/image_tools/domain/enums/image_format.dart';
import 'package:techhub_app/features/image_tools/domain/models/image_file_model.dart';
import 'package:techhub_app/features/image_tools/presentation/widgets/image_dimension_fields.dart';
import 'package:techhub_app/techhub_icons/app_icons.dart';
import 'package:techhub_app/techhub_icons/techhub_icon.dart';

/// Output format, honest quality slider, optional downscale limits, and metadata toggle.
class CompressionOptionsCard extends StatelessWidget {
  const CompressionOptionsCard({
    super.key,
    required this.config,
    required this.selectedImages,
    required this.maxWidthController,
    required this.maxHeightController,
    required this.onOutputFormatSelected,
    required this.onQualityChanged,
    required this.onMaintainAspectRatioChanged,
    required this.onStripMetadataChanged,
    this.isLocked = false,
  });

  final ImageCompressorConfig config;
  final List<ImageFileModel> selectedImages;
  final TextEditingController maxWidthController;
  final TextEditingController maxHeightController;
  final ValueChanged<CompressorOutputFormatOption> onOutputFormatSelected;
  final ValueChanged<int> onQualityChanged;
  final ValueChanged<bool> onMaintainAspectRatioChanged;
  final ValueChanged<bool> onStripMetadataChanged;
  final bool isLocked;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.techHubColors;

    final resolvedTargetFormats = selectedImages.isEmpty
        ? [config.outputFormat.resolveFor(ImageFormat.jpeg)]
        : selectedImages
              .map((f) => config.outputFormat.resolveFor(f.format))
              .toSet()
              .toList(growable: false);

    final anySupportsLossy = resolvedTargetFormats.any(
      ImageCompressorConfig.supportsLossyQuality,
    );
    final allArePng =
        resolvedTargetFormats.length == 1 &&
        resolvedTargetFormats.first == ImageFormat.png;
    final anyIsGif = resolvedTargetFormats.contains(ImageFormat.gif);
    final anyIsBmp = resolvedTargetFormats.contains(ImageFormat.bmp);
    final anyAlphaToJpeg =
        resolvedTargetFormats.contains(ImageFormat.jpeg) &&
        selectedImages.any((f) => f.metadata?.hasTransparency == true);

    final effectiveSliderQuality = config.effectiveQualityFor(
      resolvedTargetFormats.firstWhere(
        ImageCompressorConfig.supportsLossyQuality,
        orElse: () => ImageFormat.jpeg,
      ),
    );

    return TechHubCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Output & tuning', style: theme.textTheme.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Output format',
            style: theme.textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              for (final option in CompressorOutputFormatOption.values)
                ChoiceChip(
                  label: Text(option.label),
                  selected: config.outputFormat == option,
                  onSelected: isLocked
                      ? null
                      : (_) => onOutputFormatSelected(option),
                ),
            ],
          ),
          if (anyAlphaToJpeg) ...[
            const SizedBox(height: AppSpacing.sm),
            _InlineNotice(
              icon: AppIcons.warning,
              color: colors.accent,
              text:
                  'JPEG does not support transparency. Transparent regions will be flattened onto a white background.',
            ),
          ],
          if (allArePng) ...[
            const SizedBox(height: AppSpacing.sm),
            _InlineNotice(
              icon: AppIcons.information,
              color: theme.colorScheme.primary,
              text:
                  'PNG uses lossless compression, so a lossy quality slider is disabled. TechHub+ applies maximum lossless deflate (level 9) while keeping transparency. Choose WebP or JPEG for smaller files.',
            ),
          ] else if (anyIsGif) ...[
            const SizedBox(height: AppSpacing.sm),
            _InlineNotice(
              icon: AppIcons.information,
              color: colors.accent,
              text:
                  'Static GIF encoding does not support lossy quality adjustment. Animated GIFs are rejected to avoid losing frames. Choose PNG or WebP to shrink static GIFs.',
            ),
          ] else if (anyIsBmp) ...[
            const SizedBox(height: AppSpacing.sm),
            _InlineNotice(
              icon: AppIcons.information,
              color: colors.accent,
              text:
                  'BMP is uncompressed. Switch output format to JPEG, WebP, or PNG to reduce file size.',
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'Quality (JPEG / WebP)',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: anySupportsLossy ? null : colors.textSecondary,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Flexible(
                child: Text(
                  anySupportsLossy
                      ? '$effectiveSliderQuality%'
                      : 'Lossless / N/A',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.end,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: anySupportsLossy
                        ? theme.colorScheme.primary
                        : colors.textSecondary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          Slider.adaptive(
            value: effectiveSliderQuality.toDouble(),
            min: ImageCompressorConfig.minQuality.toDouble(),
            max: ImageCompressorConfig.maxQuality.toDouble(),
            divisions: 18,
            label: '$effectiveSliderQuality%',
            onChanged: isLocked || !anySupportsLossy
                ? null
                : (v) => onQualityChanged(v.round()),
          ),
          const Divider(height: AppSpacing.lg),
          ExpansionTile(
            tilePadding: EdgeInsets.zero,
            childrenPadding: const EdgeInsets.only(bottom: AppSpacing.xs),
            title: Text(
              'Optional max dimensions & metadata',
              style: theme.textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            children: [
              ImageDimensionFields(
                widthController: maxWidthController,
                heightController: maxHeightController,
                maintainAspectRatio: config.maintainAspectRatio,
                onMaintainAspectRatioChanged: onMaintainAspectRatioChanged,
                isLocked: isLocked,
                helperText:
                    'Images are only scaled down when larger than these bounds. Smaller images are never upscaled.',
              ),
              const SizedBox(height: AppSpacing.xs),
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
            ],
          ),
        ],
      ),
    );
  }
}

class _InlineNotice extends StatelessWidget {
  const _InlineNotice({
    required this.icon,
    required this.color,
    required this.text,
  });

  final String icon;
  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: AppRadii.input,
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TechHubIcon(icon, size: 16, color: color),
          const SizedBox(width: AppSpacing.xs),
          Expanded(child: Text(text, style: theme.textTheme.bodySmall)),
        ],
      ),
    );
  }
}

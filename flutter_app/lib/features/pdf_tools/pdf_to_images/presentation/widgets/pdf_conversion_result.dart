import 'package:flutter/material.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/theme/app_colors.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/features/pdf_tools/pdf_to_images/domain/models/converted_image_model.dart';
import 'package:techhub_app/features/pdf_tools/pdf_to_images/presentation/widgets/converted_image_preview.dart';
import 'package:techhub_app/features/pdf_tools/utils/pdf_size_utils.dart';
import 'package:techhub_app/features/tools/presentation/widgets/tool_common_widgets.dart';
import 'package:techhub_app/techhub_icons/app_icons.dart';
import 'package:techhub_app/techhub_icons/techhub_icon.dart';

/// Displays converted output images summary, Save All / Share All export
/// actions, and an interactive preview grid for every rendered page.
class PdfConversionResult extends StatelessWidget {
  const PdfConversionResult({
    super.key,
    required this.images,
    required this.totalOutputBytes,
    required this.durationMs,
    required this.sessionDirectoryPath,
    required this.isExporting,
    required this.onPreviewImage,
    required this.onSaveImage,
    required this.onShareImage,
    required this.onSaveAll,
    required this.onShareAll,
    required this.onConvertAnother,
  });

  final List<ConvertedImageModel> images;
  final int totalOutputBytes;
  final int durationMs;
  final String? sessionDirectoryPath;
  final bool isExporting;
  final ValueChanged<ConvertedImageModel> onPreviewImage;
  final ValueChanged<ConvertedImageModel> onSaveImage;
  final ValueChanged<ConvertedImageModel> onShareImage;
  final VoidCallback onSaveAll;
  final VoidCallback onShareAll;
  final VoidCallback onConvertAnother;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.techHubColors;
    final first = images.firstOrNull;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TechHubCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  TechHubIcon(
                    AppIcons.success,
                    size: 22,
                    color: colors.success,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Text(
                      'Converted ${images.length} Page${images.length == 1 ? '' : 's'}',
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                ],
              ),
              const Divider(),
              ToolMetricRow(
                label: 'Generated Images',
                value: '${images.length}',
                highlight: true,
              ),
              if (first != null)
                ToolMetricRow(label: 'Format', value: first.formatLabel),
              ToolMetricRow(
                label: 'Total Size',
                value: PdfSizeUtils.formatBytes(totalOutputBytes),
              ),
              if (durationMs > 0)
                ToolMetricRow(
                  label: 'Duration',
                  value: '${(durationMs / 1000).toStringAsFixed(1)} s',
                ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Images are saved in app storage${sessionDirectoryPath != null ? ' and ready to export to your device Gallery or share' : ''}.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              TechHubPrimaryButton(
                label: isExporting ? 'Exporting...' : 'Save All to Gallery',
                svgIcon: AppIcons.download,
                isExpanded: true,
                isLoading: isExporting,
                onPressed: isExporting ? null : onSaveAll,
              ),
              const SizedBox(height: AppSpacing.sm),
              TechHubSecondaryButton(
                label: images.length > 1 ? 'Share All Images' : 'Share Image',
                svgIcon: AppIcons.share,
                isExpanded: true,
                onPressed: isExporting ? null : onShareAll,
              ),
              const SizedBox(height: AppSpacing.xs),
              Center(
                child: TextButton.icon(
                  onPressed: isExporting ? null : onConvertAnother,
                  icon: const TechHubIcon(AppIcons.refresh, size: 18),
                  label: const Text('Convert Another PDF'),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        TechHubCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Converted Image Previews',
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 2),
              Text(
                'Tap any image to inspect it at full size.',
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(height: AppSpacing.md),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: images.length,
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 200,
                  mainAxisSpacing: AppSpacing.sm,
                  crossAxisSpacing: AppSpacing.sm,
                  childAspectRatio: 0.72,
                ),
                itemBuilder: (context, index) {
                  final img = images[index];
                  return ConvertedImagePreviewCard(
                    image: img,
                    isExporting: isExporting,
                    onPreview: () => onPreviewImage(img),
                    onSave: () => onSaveImage(img),
                    onShare: () => onShareImage(img),
                  );
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
}

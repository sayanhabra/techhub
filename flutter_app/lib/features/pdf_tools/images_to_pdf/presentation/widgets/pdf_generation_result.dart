import 'package:flutter/material.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/theme/app_colors.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/features/pdf_tools/core/models/pdf_processing_result.dart';
import 'package:techhub_app/features/pdf_tools/utils/pdf_size_utils.dart';
import 'package:techhub_app/features/tools/presentation/widgets/tool_common_widgets.dart';
import 'package:techhub_app/techhub_icons/app_icons.dart';
import 'package:techhub_app/techhub_icons/techhub_icon.dart';

/// Displays completed PDF file metadata alongside Open, Share, Rename, and Reset actions.
class PdfGenerationResult extends StatelessWidget {
  const PdfGenerationResult({
    super.key,
    required this.result,
    required this.isSharing,
    required this.onOpenPreview,
    required this.onShare,
    required this.onRename,
    required this.onCreateAnother,
  });

  final PdfProcessingResult result;
  final bool isSharing;
  final VoidCallback onOpenPreview;
  final VoidCallback onShare;
  final Future<void> Function(String currentName) onRename;
  final VoidCallback onCreateAnother;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.techHubColors;
    final fileName = result.outputFileName ?? 'document.pdf';
    final fileSize = result.outputFileSizeBytes ?? 0;
    final pageCount = result.document?.pageCount ?? 0;

    return TechHubCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              TechHubIcon(AppIcons.success, size: 22, color: colors.success),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  'PDF Created Successfully',
                  style: theme.textTheme.titleMedium,
                ),
              ),
              IconButton(
                tooltip: 'Rename PDF',
                onPressed: () => onRename(fileName),
                icon: const TechHubIcon(AppIcons.edit, size: 18),
              ),
            ],
          ),
          const Divider(),
          ToolMetricRow(label: 'File Name', value: fileName),
          ToolMetricRow(
            label: 'File Size',
            value: PdfSizeUtils.formatBytes(fileSize),
            highlight: true,
          ),
          ToolMetricRow(label: 'Pages', value: '$pageCount'),
          if (result.durationMs > 0)
            ToolMetricRow(
              label: 'Duration',
              value: '${(result.durationMs / 1000).toStringAsFixed(1)} s',
            ),
          const SizedBox(height: AppSpacing.md),
          TechHubPrimaryButton(
            label: 'Open PDF',
            svgIcon: AppIcons.externalLink,
            isExpanded: true,
            onPressed: onOpenPreview,
          ),
          const SizedBox(height: AppSpacing.sm),
          TechHubSecondaryButton(
            label: isSharing ? 'Sharing...' : 'Share PDF',
            svgIcon: AppIcons.share,
            isExpanded: true,
            onPressed: isSharing ? null : onShare,
          ),
          const SizedBox(height: AppSpacing.xs),
          Center(
            child: TextButton.icon(
              onPressed: onCreateAnother,
              icon: const TechHubIcon(AppIcons.refresh, size: 18),
              label: const Text('Create Another PDF'),
            ),
          ),
        ],
      ),
    );
  }
}

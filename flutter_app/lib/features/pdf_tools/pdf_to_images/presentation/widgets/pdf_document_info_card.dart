import 'package:flutter/material.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/features/pdf_tools/core/models/pdf_document_model.dart';
import 'package:techhub_app/features/pdf_tools/utils/pdf_size_utils.dart';
import 'package:techhub_app/features/tools/presentation/widgets/tool_common_widgets.dart';

/// Displays validated PDF details (filename, size, pages, page size, and metadata).
class PdfDocumentInfoCard extends StatelessWidget {
  const PdfDocumentInfoCard({super.key, required this.document});

  final PdfDocumentModel document;

  @override
  Widget build(BuildContext context) {
    final firstPage = document.pages.firstOrNull;
    final pageDimText = firstPage != null
        ? '${firstPage.width.round()} × ${firstPage.height.round()} pt'
        : null;

    return TechHubCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ToolMetricRow(label: 'File Name', value: document.fileName),
          ToolMetricRow(
            label: 'File Size',
            value: PdfSizeUtils.formatBytes(document.fileSizeBytes),
          ),
          ToolMetricRow(
            label: 'Pages',
            value: '${document.pageCount}',
            highlight: true,
          ),
          if (pageDimText != null)
            ToolMetricRow(label: 'Page Dimensions', value: pageDimText),
          if (document.pdfVersion != null ||
              document.title != null ||
              document.author != null) ...[
            const Divider(),
            if (document.title != null)
              ToolMetricRow(label: 'Title', value: document.title!),
            if (document.author != null)
              ToolMetricRow(label: 'Author', value: document.author!),
            if (document.pdfVersion != null)
              ToolMetricRow(
                label: 'PDF Version',
                value: 'v${document.pdfVersion}',
              ),
          ],
          const SizedBox(height: AppSpacing.xxs),
        ],
      ),
    );
  }
}

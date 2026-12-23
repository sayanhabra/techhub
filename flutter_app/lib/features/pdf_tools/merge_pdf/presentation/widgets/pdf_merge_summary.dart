import 'package:flutter/material.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/features/pdf_tools/merge_pdf/domain/models/merge_pdf_config.dart';

/// Merge settings card supporting collision-safe custom output filename while
/// documenting exact pdfrx vector/text preservation and metadata scope.
class PdfMergeSummary extends StatefulWidget {
  const PdfMergeSummary({
    super.key,
    required this.config,
    required this.isLocked,
    required this.onOutputFileNameChanged,
  });

  final MergePdfConfig config;
  final bool isLocked;
  final ValueChanged<String> onOutputFileNameChanged;

  @override
  State<PdfMergeSummary> createState() => _PdfMergeSummaryState();
}

class _PdfMergeSummaryState extends State<PdfMergeSummary> {
  late final TextEditingController _nameController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.config.outputFileName);
  }

  @override
  void didUpdateWidget(covariant PdfMergeSummary oldWidget) {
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

    return TechHubCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Output Settings', style: theme.textTheme.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          TechHubTextField(
            controller: _nameController,
            label: 'Output Filename (optional)',
            hintText: 'TechHub_Merged_PDF_YYYYMMDD_HHMMSS.pdf',
            onChanged: widget.isLocked ? null : widget.onOutputFileNameChanged,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Preserves original vector graphics, selectable text, embedded fonts, and mixed page sizes. Existing files are never overwritten.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

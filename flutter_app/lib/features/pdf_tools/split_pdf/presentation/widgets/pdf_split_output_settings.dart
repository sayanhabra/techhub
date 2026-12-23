import 'package:flutter/material.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/features/pdf_tools/split_pdf/domain/models/split_pdf_config.dart';

/// Output filename prefix and storage summary card for Split PDF.
class PdfSplitOutputSettings extends StatefulWidget {
  const PdfSplitOutputSettings({
    super.key,
    required this.outputPrefix,
    required this.plan,
    required this.isLocked,
    required this.onOutputPrefixChanged,
  });

  final String outputPrefix;
  final SplitPdfPlan? plan;
  final bool isLocked;
  final ValueChanged<String> onOutputPrefixChanged;

  @override
  State<PdfSplitOutputSettings> createState() => _PdfSplitOutputSettingsState();
}

class _PdfSplitOutputSettingsState extends State<PdfSplitOutputSettings> {
  late final TextEditingController _prefixController;

  @override
  void initState() {
    super.initState();
    _prefixController = TextEditingController(text: widget.outputPrefix);
  }

  @override
  void didUpdateWidget(covariant PdfSplitOutputSettings oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.outputPrefix != _prefixController.text) {
      _prefixController.text = widget.outputPrefix;
    }
  }

  @override
  void dispose() {
    _prefixController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final firstExample = widget.plan?.groups.firstOrNull?.suggestedFileName;
    final outputCount = widget.plan?.groups.length ?? 0;

    return TechHubCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Output Settings', style: theme.textTheme.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          TechHubTextField(
            controller: _prefixController,
            label: 'Filename Prefix (optional)',
            hintText: 'e.g. Report or Invoice',
            onChanged: widget.isLocked ? null : widget.onOutputPrefixChanged,
          ),
          const SizedBox(height: AppSpacing.xs),
          if (firstExample != null)
            Text(
              'Will generate $outputCount PDF file${outputCount == 1 ? '' : 's'} (e.g. $firstExample) in app documents under split_pdf/.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            )
          else
            Text(
              'Outputs are saved to a dedicated split_pdf/ session folder without overwriting original PDFs.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
        ],
      ),
    );
  }
}

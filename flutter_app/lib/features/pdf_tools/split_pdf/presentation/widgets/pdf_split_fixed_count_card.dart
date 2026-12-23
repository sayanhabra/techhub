import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/features/pdf_tools/split_pdf/domain/models/split_pdf_config.dart';
import 'package:techhub_app/features/tools/presentation/widgets/tool_common_widgets.dart';

/// Fixed page-count configuration showing quick chips and live expected output parts.
class PdfSplitFixedCountCard extends StatefulWidget {
  const PdfSplitFixedCountCard({
    super.key,
    required this.totalPages,
    required this.pagesPerFile,
    required this.plan,
    required this.isLocked,
    required this.onPagesPerFileChanged,
  });

  final int totalPages;
  final int pagesPerFile;
  final SplitPdfPlan? plan;
  final bool isLocked;
  final ValueChanged<int> onPagesPerFileChanged;

  @override
  State<PdfSplitFixedCountCard> createState() => _PdfSplitFixedCountCardState();
}

class _PdfSplitFixedCountCardState extends State<PdfSplitFixedCountCard> {
  late final TextEditingController _countController;

  @override
  void initState() {
    super.initState();
    _countController = TextEditingController(text: '${widget.pagesPerFile}');
  }

  @override
  void didUpdateWidget(covariant PdfSplitFixedCountCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    final nextText = '${widget.pagesPerFile}';
    if (nextText != _countController.text &&
        int.tryParse(_countController.text.trim()) != widget.pagesPerFile) {
      _countController.text = nextText;
    }
  }

  @override
  void dispose() {
    _countController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final expectedCount = widget.plan?.groups.length ?? 0;
    final presets = [
      1,
      2,
      5,
      10,
      20,
    ].where((n) => n <= widget.totalPages).toList(growable: false);

    return TechHubCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Pages per Output PDF', style: theme.textTheme.titleMedium),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Remaining trailing pages automatically form the last smaller file.',
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: AppSpacing.sm),
          if (presets.isNotEmpty) ...[
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                for (final n in presets)
                  ChoiceChip(
                    label: Text('$n ${n == 1 ? 'page' : 'pages'}'),
                    selected: widget.pagesPerFile == n,
                    onSelected: widget.isLocked
                        ? null
                        : (_) {
                            _countController.text = '$n';
                            widget.onPagesPerFileChanged(n);
                          },
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
          TextField(
            controller: _countController,
            enabled: !widget.isLocked,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: InputDecoration(
              labelText: 'Pages per file (1–${widget.totalPages})',
              errorText: widget.plan?.errorMessage,
            ),
            onChanged: (raw) {
              final parsed = int.tryParse(raw.trim());
              widget.onPagesPerFileChanged(parsed ?? 0);
            },
          ),
          const SizedBox(height: AppSpacing.sm),
          ToolMetricRow(label: 'Total Pages', value: '${widget.totalPages}'),
          ToolMetricRow(
            label: 'Pages per File',
            value: widget.pagesPerFile > 0 ? '${widget.pagesPerFile}' : '—',
          ),
          ToolMetricRow(
            label: 'Expected Output Files',
            value: expectedCount > 0 ? '$expectedCount' : '—',
            highlight: expectedCount > 0,
          ),
        ],
      ),
    );
  }
}

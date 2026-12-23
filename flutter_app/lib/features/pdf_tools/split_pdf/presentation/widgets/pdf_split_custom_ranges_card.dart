import 'package:flutter/material.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/theme/app_colors.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/features/pdf_tools/split_pdf/domain/models/split_pdf_config.dart';
import 'package:techhub_app/features/pdf_tools/utils/pdf_page_range_utils.dart';
import 'package:techhub_app/techhub_icons/app_icons.dart';
import 'package:techhub_app/techhub_icons/techhub_icon.dart';

/// Add, edit, and remove custom page-range groups (`1-5`, `6-10`, `1,3,5`) with
/// live validation, overlap detection, gap warnings, and output group preview.
class PdfSplitCustomRangesCard extends StatefulWidget {
  const PdfSplitCustomRangesCard({
    super.key,
    required this.totalPages,
    required this.entries,
    required this.plan,
    required this.isLocked,
    required this.onAddRange,
    required this.onUpdateRange,
    required this.onRemoveRange,
  });

  final int totalPages;
  final List<SplitPdfCustomRangeEntry> entries;
  final SplitPdfPlan? plan;
  final bool isLocked;
  final VoidCallback onAddRange;
  final void Function(String id, String expression) onUpdateRange;
  final ValueChanged<String> onRemoveRange;

  @override
  State<PdfSplitCustomRangesCard> createState() =>
      _PdfSplitCustomRangesCardState();
}

class _PdfSplitCustomRangesCardState extends State<PdfSplitCustomRangesCard> {
  final Map<String, TextEditingController> _controllers = {};

  @override
  void initState() {
    super.initState();
    _syncControllers();
  }

  @override
  void didUpdateWidget(covariant PdfSplitCustomRangesCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncControllers();
  }

  void _syncControllers() {
    final activeIds = widget.entries.map((e) => e.id).toSet();
    final staleIds = _controllers.keys
        .where((k) => !activeIds.contains(k))
        .toList();
    for (final stale in staleIds) {
      _controllers.remove(stale)?.dispose();
    }
    for (final entry in widget.entries) {
      final ctrl = _controllers.putIfAbsent(
        entry.id,
        () => TextEditingController(text: entry.expression),
      );
      if (ctrl.text != entry.expression) {
        ctrl.text = entry.expression;
      }
    }
  }

  @override
  void dispose() {
    for (final ctrl in _controllers.values) {
      ctrl.dispose();
    }
    _controllers.clear();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.techHubColors;
    final p = widget.plan;

    return TechHubCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Custom Page Ranges (1–${widget.totalPages})',
                  style: theme.textTheme.titleMedium,
                ),
              ),
              TextButton.icon(
                onPressed: widget.isLocked ? null : widget.onAddRange,
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text('Add Range'),
              ),
            ],
          ),
          Text(
            'Each range creates one PDF part (e.g. 1-5, 6-10 or 1,3,5).',
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: AppSpacing.md),
          for (var i = 0; i < widget.entries.length; i++) ...[
            Builder(
              builder: (context) {
                final entry = widget.entries[i];
                final parsed = PdfPageRangeUtils.parseStrict(
                  entry.expression,
                  widget.totalPages,
                );
                return Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: TechHubTextField(
                          controller: _controllers[entry.id]!,
                          label: 'Part ${i + 1} Range',
                          hintText: 'e.g. 1-5 or 2,4,6',
                          errorText: entry.expression.trim().isEmpty
                              ? null
                              : parsed.errorMessage,
                          onChanged: widget.isLocked
                              ? null
                              : (val) => widget.onUpdateRange(entry.id, val),
                        ),
                      ),
                      if (widget.entries.length > 1) ...[
                        const SizedBox(width: AppSpacing.xs),
                        IconButton(
                          tooltip: 'Remove Range',
                          onPressed: widget.isLocked
                              ? null
                              : () => widget.onRemoveRange(entry.id),
                          icon: TechHubIcon(
                            AppIcons.delete,
                            size: 18,
                            color: widget.isLocked
                                ? theme.disabledColor
                                : theme.colorScheme.error,
                          ),
                        ),
                      ],
                    ],
                  ),
                );
              },
            ),
          ],
          if (p != null && p.errorMessage != null) ...[
            Text(
              p.errorMessage!,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.error,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
          ],
          if (p != null && p.isValid && p.gapPages.isNotEmpty) ...[
            Container(
              padding: const EdgeInsets.all(AppSpacing.xs),
              decoration: BoxDecoration(
                color: colors.accent.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TechHubIcon(AppIcons.warning, size: 16, color: colors.accent),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Text(
                      'Unselected gap pages (${PdfPageRangeUtils.formatPageSummary(p.gapPages)}) will not appear in any split PDF.',
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
          if (p != null && p.groups.isNotEmpty) ...[
            Text(
              'Output Preview (${p.groups.length} file${p.groups.length == 1 ? '' : 's'})',
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            for (final group in p.groups)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  'Part ${group.partNumber}: ${group.pageRangeLabel} (${group.pageNumbers.length} page${group.pageNumbers.length == 1 ? '' : 's'})',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }
}

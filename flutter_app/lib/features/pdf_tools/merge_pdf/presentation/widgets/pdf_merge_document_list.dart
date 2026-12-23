import 'package:flutter/material.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/features/pdf_tools/merge_pdf/domain/models/merge_pdf_document_model.dart';
import 'package:techhub_app/features/pdf_tools/merge_pdf/presentation/widgets/pdf_merge_document_card.dart';
import 'package:techhub_app/techhub_icons/app_icons.dart';

/// Ordered drag-and-drop list of selected PDFs preserving sequence #1..N.
class PdfMergeDocumentList extends StatelessWidget {
  const PdfMergeDocumentList({
    super.key,
    required this.documents,
    required this.isLocked,
    required this.onReorder,
    required this.onPreview,
    required this.onUnlock,
    required this.onRemove,
  });

  final List<MergePdfDocumentModel> documents;
  final bool isLocked;
  final void Function(int oldIndex, int newIndex) onReorder;
  final ValueChanged<MergePdfDocumentModel> onPreview;
  final ValueChanged<MergePdfDocumentModel> onUnlock;
  final ValueChanged<String> onRemove;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (documents.isEmpty) {
      return const TechHubCard(
        child: TechHubEmptyState(
          icon: Icons.picture_as_pdf_outlined,
          svgIcon: AppIcons.pdfMerge,
          title: 'No PDFs Selected',
          subtitle:
              'Tap Add PDFs above to select at least two PDF documents to combine.',
        ),
      );
    }

    return TechHubCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Merge Order (${documents.length} PDF${documents.length == 1 ? '' : 's'})',
                  style: theme.textTheme.titleMedium,
                ),
              ),
              Text('Drag handles to reorder', style: theme.textTheme.bodySmall),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            documents.length < 2
                ? 'Add at least one more PDF document to enable merging.'
                : 'Pages inside each PDF stay unchanged; output follows order #1 to #${documents.length}.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          ReorderableListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            buildDefaultDragHandles: false,
            itemCount: documents.length,
            onReorderItem: onReorder,
            itemBuilder: (context, index) {
              final doc = documents[index];
              return PdfMergeDocumentCard(
                key: ValueKey(doc.id),
                item: doc,
                index: index,
                isLocked: isLocked,
                onPreview: () => onPreview(doc),
                onUnlock: () => onUnlock(doc),
                onRemove: () => onRemove(doc.id),
              );
            },
          ),
        ],
      ),
    );
  }
}

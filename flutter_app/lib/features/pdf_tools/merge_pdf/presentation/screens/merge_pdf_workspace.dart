import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/theme/app_colors.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/features/pdf_tools/images_to_pdf/presentation/screens/pdf_preview_screen.dart';
import 'package:techhub_app/features/pdf_tools/merge_pdf/domain/models/merge_pdf_document_model.dart';
import 'package:techhub_app/features/pdf_tools/merge_pdf/presentation/widgets/pdf_merge_document_list.dart';
import 'package:techhub_app/features/pdf_tools/merge_pdf/presentation/widgets/pdf_merge_progress.dart';
import 'package:techhub_app/features/pdf_tools/merge_pdf/presentation/widgets/pdf_merge_result.dart';
import 'package:techhub_app/features/pdf_tools/merge_pdf/presentation/widgets/pdf_merge_selection_area.dart';
import 'package:techhub_app/features/pdf_tools/merge_pdf/presentation/widgets/pdf_merge_summary.dart';
import 'package:techhub_app/features/pdf_tools/merge_pdf/providers/merge_pdf_provider.dart';
import 'package:techhub_app/features/tools/presentation/widgets/tool_common_widgets.dart';
import 'package:techhub_app/techhub_icons/app_icons.dart';
import 'package:techhub_app/techhub_icons/techhub_icon.dart';

/// Offline Merge PDF workspace mapped to catalog slug `pdf-merge`.
class MergePdfWorkspace extends ConsumerWidget {
  const MergePdfWorkspace({super.key, required this.toolName});

  final String toolName;

  void _showSnack(
    BuildContext context,
    String message, {
    bool isError = false,
  }) {
    final theme = Theme.of(context);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          backgroundColor: isError ? theme.colorScheme.error : null,
          content: Text(
            message,
            style: isError ? TextStyle(color: theme.colorScheme.onError) : null,
          ),
        ),
      );
  }

  Future<void> _showUnlockDialog(
    BuildContext context,
    MergePdfController controller,
    MergePdfDocumentModel doc,
  ) async {
    final textController = TextEditingController();
    var obscure = true;

    final submitted = await showDialog<String>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (ctx, setModalState) => AlertDialog(
          title: Text('Unlock ${doc.fileName}'),
          content: TextField(
            controller: textController,
            obscureText: obscure,
            autofocus: true,
            textInputAction: TextInputAction.done,
            onSubmitted: (val) => Navigator.of(dialogContext).pop(val),
            decoration: InputDecoration(
              labelText: 'PDF Password',
              suffixIcon: IconButton(
                tooltip: obscure ? 'Show password' : 'Hide password',
                onPressed: () => setModalState(() => obscure = !obscure),
                icon: Icon(obscure ? Icons.visibility : Icons.visibility_off),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () =>
                  Navigator.of(dialogContext).pop(textController.text),
              child: const Text('Unlock'),
            ),
          ],
        ),
      ),
    );
    textController.dispose();

    if (submitted == null || submitted.isEmpty || !context.mounted) return;
    final unlocked = await controller.unlockDocument(doc.id, submitted);
    if (!context.mounted) return;
    if (unlocked) {
      _showSnack(context, 'Unlocked ${doc.fileName}.');
    } else {
      _showSnack(
        context,
        'Could not unlock ${doc.fileName}. Check the password.',
        isError: true,
      );
    }
  }

  void _openPreview(
    BuildContext context, {
    required String filePath,
    required String fileName,
    String? password,
    Future<void> Function()? onShare,
    bool showShareButton = true,
  }) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => PdfPreviewScreen(
          filePath: filePath,
          fileName: fileName,
          password: password,
          onShare: onShare,
          showShareButton: showShareButton,
        ),
      ),
    );
  }

  Future<void> _shareMergedPdf(
    BuildContext context,
    MergePdfController controller,
  ) async {
    final outcome = await controller.shareMergedPdf();
    if (!context.mounted) return;
    if (outcome == MergePdfShareOutcome.cancelled) {
      _showSnack(context, 'Sharing cancelled.');
    } else if (outcome == MergePdfShareOutcome.failed) {
      _showSnack(
        context,
        'Unable to share merged PDF right now.',
        isError: true,
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colors = context.techHubColors;
    final state = ref.watch(mergePdfControllerProvider);
    final controller = ref.read(mergePdfControllerProvider.notifier);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TechHubCard(
          backgroundColor: colors.surfaceVariant,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          child: Row(
            children: [
              TechHubIcon(
                AppIcons.pdfMerge,
                size: 18,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  'Combine multiple PDFs offline in your exact sequence while keeping original text and vector quality.',
                  style: theme.textTheme.bodySmall,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        if (state.error != null) ...[
          ToolInlineError(message: state.error!.userMessage),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: controller.clearError,
              child: const Text('Dismiss'),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        if (state.rejectedFiles.isNotEmpty ||
            state.duplicateSkippedNames.isNotEmpty) ...[
          TechHubCard(
            backgroundColor: colors.accent.withValues(alpha: 0.12),
            padding: const EdgeInsets.all(AppSpacing.sm),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    TechHubIcon(
                      AppIcons.warning,
                      size: 18,
                      color: colors.accent,
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Expanded(
                      child: Text(
                        'Some selected files were skipped',
                        style: theme.textTheme.titleSmall,
                      ),
                    ),
                    TextButton(
                      onPressed: controller.dismissNotices,
                      child: const Text('Dismiss'),
                    ),
                  ],
                ),
                for (final rejected in state.rejectedFiles)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      '• ${rejected.fileName}: ${rejected.reason}',
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
                if (state.duplicateSkippedNames.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      '• Duplicate skipped: ${state.duplicateSkippedNames.join(', ')}',
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        PdfMergeSelectionArea(
          documentCount: state.documentCount,
          totalPageCount: state.totalPageCount,
          totalInputBytes: state.totalInputBytes,
          isBusy: state.isPicking || state.isMerging,
          onAddPdfs: controller.addPdfs,
          onClearAll: controller.clearAllDocuments,
        ),
        const SizedBox(height: AppSpacing.md),
        PdfMergeDocumentList(
          documents: state.documents,
          isLocked: state.isMerging,
          onReorder: controller.reorderDocuments,
          onPreview: (doc) => _openPreview(
            context,
            filePath: doc.filePath,
            fileName: doc.fileName,
            password: controller.passwordForDocument(doc.id),
            showShareButton: false,
          ),
          onUnlock: (doc) => _showUnlockDialog(context, controller, doc),
          onRemove: controller.removeDocument,
        ),
        if (state.hasLockedDocuments) ...[
          const SizedBox(height: AppSpacing.md),
          TechHubCard(
            backgroundColor: colors.accent.withValues(alpha: 0.12),
            padding: const EdgeInsets.all(AppSpacing.sm),
            child: Row(
              children: [
                TechHubIcon(AppIcons.lock, size: 18, color: colors.accent),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Text(
                    'Unlock password-protected PDFs (or remove them) before merging.',
                    style: theme.textTheme.bodySmall,
                  ),
                ),
              ],
            ),
          ),
        ],
        if (state.documents.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.md),
          PdfMergeSummary(
            config: state.config,
            isLocked: state.isMerging,
            onOutputFileNameChanged: controller.updateOutputFileName,
          ),
        ],
        const SizedBox(height: AppSpacing.md),
        TechHubPrimaryButton(
          label: state.isMerging
              ? 'Merging PDFs...'
              : state.documentCount >= 2
              ? 'Merge ${state.documentCount} PDFs (${state.totalPageCount} Pages)'
              : 'Merge PDFs',
          svgIcon: AppIcons.pdfMerge,
          isLoading: state.isMerging,
          isExpanded: true,
          onPressed: state.canMerge
              ? () => controller.mergePdfs(toolName: toolName)
              : null,
        ),
        if (state.isMerging && state.progress != null) ...[
          const SizedBox(height: AppSpacing.md),
          PdfMergeProgress(
            progress: state.progress!,
            totalPages: state.totalPageCount,
            isFinalizingWrite: state.isFinalizingWrite,
            onCancel: controller.cancelMerge,
          ),
        ],
        if (state.result != null) ...[
          const SizedBox(height: AppSpacing.md),
          PdfMergeResult(
            result: state.result!,
            isSharing: state.isSharing,
            onOpenPreview: () {
              final res = state.result!;
              _openPreview(
                context,
                filePath: res.outputFilePath,
                fileName: res.outputFileName,
                onShare: () => _shareMergedPdf(context, controller),
              );
            },
            onShare: () => _shareMergedPdf(context, controller),
            onMergeMore: controller.mergeMore,
          ),
        ],
      ],
    );
  }
}

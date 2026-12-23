import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/theme/app_colors.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/features/pdf_tools/images_to_pdf/presentation/screens/pdf_preview_screen.dart';
import 'package:techhub_app/features/pdf_tools/pdf_to_images/presentation/widgets/pdf_document_info_card.dart';
import 'package:techhub_app/features/pdf_tools/split_pdf/domain/models/split_pdf_mode.dart';
import 'package:techhub_app/features/pdf_tools/split_pdf/domain/models/split_pdf_output_item.dart';
import 'package:techhub_app/features/pdf_tools/split_pdf/presentation/widgets/pdf_split_custom_ranges_card.dart';
import 'package:techhub_app/features/pdf_tools/split_pdf/presentation/widgets/pdf_split_fixed_count_card.dart';
import 'package:techhub_app/features/pdf_tools/split_pdf/presentation/widgets/pdf_split_mode_selector.dart';
import 'package:techhub_app/features/pdf_tools/split_pdf/presentation/widgets/pdf_split_output_settings.dart';
import 'package:techhub_app/features/pdf_tools/split_pdf/presentation/widgets/pdf_split_page_grid.dart';
import 'package:techhub_app/features/pdf_tools/split_pdf/presentation/widgets/pdf_split_progress.dart';
import 'package:techhub_app/features/pdf_tools/split_pdf/presentation/widgets/pdf_split_result.dart';
import 'package:techhub_app/features/pdf_tools/split_pdf/presentation/widgets/pdf_split_selection_area.dart';
import 'package:techhub_app/features/pdf_tools/split_pdf/providers/split_pdf_provider.dart';
import 'package:techhub_app/features/tools/presentation/widgets/tool_common_widgets.dart';
import 'package:techhub_app/techhub_icons/app_icons.dart';
import 'package:techhub_app/techhub_icons/techhub_icon.dart';

/// Offline Split PDF workspace mapped to catalog slug `pdf-split`.
class SplitPdfWorkspace extends ConsumerWidget {
  const SplitPdfWorkspace({super.key, required this.toolName});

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

  Future<void> _showRenameDialog(
    BuildContext context,
    SplitPdfController controller,
    SplitPdfOutputItem item,
  ) async {
    final cleanDefault = item.fileName.toLowerCase().endsWith('.pdf')
        ? item.fileName.substring(0, item.fileName.length - 4)
        : item.fileName;
    final textController = TextEditingController(text: cleanDefault);

    final desired = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Rename Output PDF'),
        content: TextField(
          controller: textController,
          autofocus: true,
          decoration: const InputDecoration(
            labelText: 'File Name',
            suffixText: '.pdf',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.of(dialogContext).pop(textController.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    textController.dispose();

    if (desired == null || desired.isEmpty || !context.mounted) return;
    final ok = await controller.renameOutputFile(item, desired);
    if (ok && context.mounted) {
      _showSnack(context, 'Renamed output PDF.');
    }
  }

  Future<void> _shareOutputs(
    BuildContext context,
    SplitPdfController controller,
    List<SplitPdfOutputItem> targets, {
    String? subjectText,
  }) async {
    final outcome = await controller.shareOutputs(
      targets,
      subjectText: subjectText,
    );
    if (!context.mounted) return;
    if (outcome == SplitPdfShareOutcome.cancelled) {
      _showSnack(context, 'Sharing cancelled.');
    } else if (outcome == SplitPdfShareOutcome.failed) {
      _showSnack(
        context,
        'Unable to share output PDF${targets.length > 1 ? 's' : ''}.',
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

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colors = context.techHubColors;
    final state = ref.watch(splitPdfControllerProvider);
    final controller = ref.read(splitPdfControllerProvider.notifier);
    final doc = state.document;
    final plan = state.plan;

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
                AppIcons.pdfSplit,
                size: 18,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  'Split a PDF by every page, custom ranges, fixed size groups, or selected pages offline.',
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
        PdfSplitSelectionArea(
          hasDocument: doc != null,
          isBusy: state.isPicking || state.isSplitting,
          onSelectOrReplace: controller.pickPdf,
          onPreviewSource: () {
            if (doc == null) return;
            _openPreview(
              context,
              filePath: doc.filePath,
              fileName: doc.fileName,
              password: controller.unlockedPassword,
              showShareButton: false,
            );
          },
          onRemove: controller.clearPdf,
        ),
        if (state.needsPassword) ...[
          const SizedBox(height: AppSpacing.md),
          _SplitPasswordUnlockCard(
            isBusy: state.isPicking,
            onUnlock: controller.unlockWithPassword,
            onCancel: controller.clearPdf,
          ),
        ],
        if (doc != null) ...[
          const SizedBox(height: AppSpacing.md),
          PdfDocumentInfoCard(document: doc),
          const SizedBox(height: AppSpacing.md),
          PdfSplitModeSelector(
            selectedMode: state.config.mode,
            isLocked: state.isSplitting,
            onModeChanged: controller.setMode,
          ),
          const SizedBox(height: AppSpacing.md),
          switch (state.config.mode) {
            SplitPdfMode.everyPage => TechHubCard(
              child: Text(
                'Creates ${doc.pageCount} separate single-page PDFs (Page_001.pdf to Page_${doc.pageCount.toString().padLeft(3, '0')}.pdf).',
                style: theme.textTheme.bodySmall,
              ),
            ),
            SplitPdfMode.customRanges => PdfSplitCustomRangesCard(
              totalPages: doc.pageCount,
              entries: state.config.customRanges,
              plan: plan,
              isLocked: state.isSplitting,
              onAddRange: controller.addCustomRange,
              onUpdateRange: controller.updateCustomRange,
              onRemoveRange: controller.removeCustomRange,
            ),
            SplitPdfMode.fixedPageCount => PdfSplitFixedCountCard(
              totalPages: doc.pageCount,
              pagesPerFile: state.config.fixedPagesPerFile,
              plan: plan,
              isLocked: state.isSplitting,
              onPagesPerFileChanged: controller.setFixedPagesPerFile,
            ),
            SplitPdfMode.extractSelected => PdfSplitPageGrid(
              totalPages: doc.pageCount,
              selectedPageNumbers: state.config.selectedPageNumbers,
              thumbnails: state.thumbnails,
              loadingThumbnails: state.loadingThumbnails,
              isLocked: state.isSplitting,
              onTogglePage: controller.toggleExtractPage,
              onSelectAll: controller.selectAllExtractPages,
              onDeselectAll: controller.deselectAllExtractPages,
              onRequestThumbnail: controller.requestThumbnail,
            ),
          },
          const SizedBox(height: AppSpacing.md),
          PdfSplitOutputSettings(
            outputPrefix: state.config.outputPrefix,
            plan: plan,
            isLocked: state.isSplitting,
            onOutputPrefixChanged: controller.setOutputPrefix,
          ),
          const SizedBox(height: AppSpacing.md),
          TechHubPrimaryButton(
            label: state.isSplitting
                ? 'Splitting PDF...'
                : state.expectedOutputCount > 0
                ? 'Split into ${state.expectedOutputCount} PDF${state.expectedOutputCount == 1 ? '' : 's'}'
                : 'Split PDF',
            svgIcon: AppIcons.pdfSplit,
            isLoading: state.isSplitting,
            isExpanded: true,
            onPressed: state.canSplit
                ? () => controller.splitPdf(toolName: toolName)
                : null,
          ),
        ],
        if (state.isSplitting && state.progress != null) ...[
          const SizedBox(height: AppSpacing.md),
          PdfSplitProgress(
            mode: state.config.mode,
            progress: state.progress!,
            isFinalizingPart: state.isFinalizingPart,
            onCancel: controller.cancelSplit,
          ),
        ],
        if (state.hasResult) ...[
          const SizedBox(height: AppSpacing.md),
          PdfSplitResult(
            result: state.result!,
            isSharing: state.isSharing,
            onPreviewOutput: (item) => _openPreview(
              context,
              filePath: item.filePath,
              fileName: item.fileName,
              onShare: () => _shareOutputs(context, controller, [
                item,
              ], subjectText: item.fileName),
            ),
            onRenameOutput: (item) =>
                _showRenameDialog(context, controller, item),
            onShareOutput: (item) => _shareOutputs(context, controller, [
              item,
            ], subjectText: item.fileName),
            onShareAll: () => _shareOutputs(
              context,
              controller,
              state.result!.outputs,
              subjectText: '${doc?.fileName ?? 'PDF'} split files',
            ),
            onSplitAnother: controller.clearPdf,
          ),
        ],
      ],
    );
  }
}

class _SplitPasswordUnlockCard extends StatefulWidget {
  const _SplitPasswordUnlockCard({
    required this.isBusy,
    required this.onUnlock,
    required this.onCancel,
  });

  final bool isBusy;
  final Future<void> Function(String password) onUnlock;
  final VoidCallback onCancel;

  @override
  State<_SplitPasswordUnlockCard> createState() =>
      _SplitPasswordUnlockCardState();
}

class _SplitPasswordUnlockCardState extends State<_SplitPasswordUnlockCard> {
  final TextEditingController _passwordController = TextEditingController();
  bool _obscureText = true;

  @override
  void dispose() {
    _passwordController.dispose();
    super.dispose();
  }

  void _submit() {
    final value = _passwordController.text;
    if (value.isEmpty || widget.isBusy) return;
    widget.onUnlock(value);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return TechHubCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              TechHubIcon(
                AppIcons.lock,
                size: 18,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  'Password Protected PDF',
                  style: theme.textTheme.titleMedium,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Enter the PDF password to inspect pages and split this document.',
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: AppSpacing.sm),
          TextField(
            controller: _passwordController,
            obscureText: _obscureText,
            enabled: !widget.isBusy,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _submit(),
            decoration: InputDecoration(
              labelText: 'PDF Password',
              suffixIcon: IconButton(
                tooltip: _obscureText ? 'Show password' : 'Hide password',
                onPressed: () {
                  setState(() => _obscureText = !_obscureText);
                },
                icon: Icon(
                  _obscureText ? Icons.visibility : Icons.visibility_off,
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: widget.isBusy ? null : widget.onCancel,
                  child: const Text('Cancel'),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                flex: 2,
                child: TechHubPrimaryButton(
                  label: widget.isBusy ? 'Unlocking...' : 'Unlock PDF',
                  isLoading: widget.isBusy,
                  isExpanded: true,
                  onPressed: widget.isBusy ? null : _submit,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/theme/app_colors.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/features/pdf_tools/compress_pdf/presentation/widgets/compression_advanced_settings.dart';
import 'package:techhub_app/features/pdf_tools/compress_pdf/presentation/widgets/compression_progress.dart';
import 'package:techhub_app/features/pdf_tools/compress_pdf/presentation/widgets/compression_quality_selector.dart';
import 'package:techhub_app/features/pdf_tools/compress_pdf/presentation/widgets/compression_result_card.dart';
import 'package:techhub_app/features/pdf_tools/compress_pdf/providers/compress_pdf_provider.dart';
import 'package:techhub_app/features/pdf_tools/images_to_pdf/presentation/screens/pdf_preview_screen.dart';
import 'package:techhub_app/features/pdf_tools/pdf_to_images/presentation/widgets/pdf_document_info_card.dart';
import 'package:techhub_app/features/tools/presentation/widgets/tool_common_widgets.dart';
import 'package:techhub_app/techhub_icons/app_icons.dart';
import 'package:techhub_app/techhub_icons/techhub_icon.dart';

/// Offline Compress PDF workspace mapped to catalog slug `pdf-compress`.
class CompressPdfWorkspace extends ConsumerWidget {
  const CompressPdfWorkspace({super.key, required this.toolName});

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

  Future<void> _shareCompressedPdf(
    BuildContext context,
    CompressPdfController controller,
  ) async {
    final outcome = await controller.shareCompressedPdf();
    if (!context.mounted) return;
    if (outcome == CompressPdfShareOutcome.cancelled) {
      _showSnack(context, 'Sharing cancelled.');
    } else if (outcome == CompressPdfShareOutcome.failed) {
      _showSnack(
        context,
        'Unable to share compressed PDF right now.',
        isError: true,
      );
    }

    Future<void> _saveCompressedPdf(
      BuildContext context,
      CompressPdfController controller,
    ) async {
      final outcome = await controller.saveCompressedPdf();
      if (!context.mounted) return;
      if (outcome == CompressPdfSaveOutcome.cancelled) {
        _showSnack(context, 'Save cancelled.');
      } else if (outcome == CompressPdfSaveOutcome.success) {
        _showSnack(context, 'Compressed PDF saved.');
      } else {
        _showSnack(context, 'Unable to save compressed PDF.', isError: true);
      }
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
    final state = ref.watch(compressPdfControllerProvider);
    final controller = ref.read(compressPdfControllerProvider.notifier);
    final doc = state.document;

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
                AppIcons.pdfCompress,
                size: 18,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  'Reduce PDF size offline by optimizing embedded images and rewriting structure while keeping searchable text and vectors.',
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
        if (state.discardNotice != null) ...[
          TechHubCard(
            backgroundColor: colors.accent.withValues(alpha: 0.12),
            padding: const EdgeInsets.all(AppSpacing.sm),
            child: Row(
              children: [
                TechHubIcon(AppIcons.warning, size: 18, color: colors.accent),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Text(
                    state.discardNotice!,
                    style: theme.textTheme.bodySmall,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        TechHubCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                doc != null ? 'Selected PDF' : 'Select PDF Document',
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 2),
              Text(
                'Your original file is never overwritten.',
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: TechHubSecondaryButton(
                      label: doc != null ? 'Replace PDF' : 'Select PDF',
                      svgIcon: AppIcons.pdfCompress,
                      isExpanded: true,
                      onPressed: (state.isPicking || state.isCompressing)
                          ? null
                          : controller.pickPdf,
                    ),
                  ),
                  if (doc != null) ...[
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: (state.isPicking || state.isCompressing)
                            ? null
                            : controller.clearPdf,
                        child: const Text('Clear'),
                      ),
                    ),
                  ],
                ],
              ),
              if (doc != null) ...[
                const SizedBox(height: AppSpacing.xs),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: (state.isPicking || state.isCompressing)
                        ? null
                        : () => _openPreview(
                            context,
                            filePath: doc.filePath,
                            fileName: doc.fileName,
                            password: controller.unlockedPassword,
                            showShareButton: false,
                          ),
                    icon: const Icon(Icons.visibility_outlined, size: 18),
                    label: const Text('Preview Original PDF'),
                  ),
                ),
              ],
            ],
          ),
        ),
        if (state.needsPassword) ...[
          const SizedBox(height: AppSpacing.md),
          _CompressPasswordUnlockCard(
            isBusy: state.isPicking,
            onUnlock: controller.unlockWithPassword,
            onCancel: controller.clearPdf,
          ),
        ],
        if (doc != null) ...[
          const SizedBox(height: AppSpacing.md),
          PdfDocumentInfoCard(document: doc),
          const SizedBox(height: AppSpacing.md),
          CompressionQualitySelector(
            selectedPreset: state.config.preset,
            isLocked: state.isCompressing,
            onSelected: controller.selectPreset,
            customTargetSizeBytes: state.config.customTargetSizeBytes,
            customTargetSizeUnit: state.config.customTargetSizeUnit,
            onCustomTargetChanged: (bytes) => bytes == null
                ? controller.clearCustomTargetSize()
                : controller.setCustomTargetSize(bytes: bytes),
            onCustomTargetUnitChanged: controller.setCustomTargetSizeUnit,
          ),
          const SizedBox(height: AppSpacing.md),
          CompressionAdvancedSettings(
            config: state.config,
            isLocked: state.isCompressing,
            onChanged: controller.updateConfig,
          ),
          const SizedBox(height: AppSpacing.md),
          TechHubPrimaryButton(
            label: state.isCompressing ? 'Compressing PDF...' : 'Compress PDF',
            svgIcon: AppIcons.pdfCompress,
            isLoading: state.isCompressing,
            isExpanded: true,
            onPressed: state.canCompress
                ? () => controller.compressPdf(toolName: toolName)
                : null,
          ),
        ],
        if (state.isCompressing && state.progress != null) ...[
          const SizedBox(height: AppSpacing.md),
          CompressionProgressCard(
            progress: state.progress!,
            isFinalizingWrite: state.isFinalizingWrite,
            onCancel: controller.cancelCompression,
          ),
        ],
        if (state.hasResult) ...[
          const SizedBox(height: AppSpacing.md),
          CompressionResultCard(
            result: state.result!,
            isSharing: state.isSharing,
            isSaving: state.isSaving,
            onOpenPreview: () {
              final res = state.result!;
              _openPreview(
                context,
                filePath: res.outputFilePath,
                fileName: res.outputFileName,
                password: controller.unlockedPassword,
                onShare: () => _shareCompressedPdf(context, controller),
                onSave: () => _saveCompressedPdf(context, controller),
              );
            },
            onShare: () => _shareCompressedPdf(context, controller),
            onDiscardLarger: controller.discardLargerOutput,
            onCompressAnother: controller.clearPdf,
          ),
        ],
      ],
    );
  }
}

class _CompressPasswordUnlockCard extends StatefulWidget {
  const _CompressPasswordUnlockCard({
    required this.isBusy,
    required this.onUnlock,
    required this.onCancel,
  });

  final bool isBusy;
  final Future<void> Function(String password) onUnlock;
  final VoidCallback onCancel;

  @override
  State<_CompressPasswordUnlockCard> createState() =>
      _CompressPasswordUnlockCardState();
}

class _CompressPasswordUnlockCardState
    extends State<_CompressPasswordUnlockCard> {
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
            'Enter the PDF password to inspect and compress this document.',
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

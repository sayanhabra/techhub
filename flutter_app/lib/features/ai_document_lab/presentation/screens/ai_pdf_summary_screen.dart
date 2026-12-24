import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:techhub_app/core/constants/app_radii.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/routing/app_routes.dart';
import 'package:techhub_app/core/theme/app_colors.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/features/ai_document_lab/domain/entities/pdf_summary_entities.dart';
import 'package:techhub_app/features/ai_document_lab/presentation/controllers/pdf_summary_controller.dart';
import 'package:techhub_app/features/ai_document_lab/presentation/widgets/pdf_summary_config_sheet.dart';
import 'package:techhub_app/features/ai_document_lab/presentation/widgets/pdf_summary_widgets.dart';
import 'package:techhub_app/features/auth/presentation/controllers/auth_controller.dart';
import 'package:techhub_app/l10n/generated/app_localizations.dart';

/// End-to-end AI PDF Summary screen inside the independent AI Document Lab module.
///
/// Never uploads files automatically on selection — requires explicit user tap
/// on the sticky primary Generate Summary button.
class AiPdfSummaryScreen extends ConsumerStatefulWidget {
  const AiPdfSummaryScreen({super.key});

  @override
  ConsumerState<AiPdfSummaryScreen> createState() => _AiPdfSummaryScreenState();
}

class _AiPdfSummaryScreenState extends ConsumerState<AiPdfSummaryScreen> {
  bool _initializedLocale = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initializedLocale) {
      _initializedLocale = true;
      final localeCode = Localizations.localeOf(context).languageCode;
      final supported = AppLocalizations.supportedLocales
          .map((l) => l.languageCode)
          .toList(growable: false);
      Future.microtask(() {
        if (!mounted) return;
        ref
            .read(pdfSummaryControllerProvider.notifier)
            .setDefaultLanguageIfUnset(localeCode, supported);
      });
    }
  }

  String _formatResultText(AppLocalizations l10n, PdfSummaryResult result) {
    return result.toShareableText(
      overviewLabel: l10n.aiPdfSumOverviewLabel,
      takeawaysLabel: l10n.aiPdfSumTakeawaysLabel,
      notesLabel: l10n.aiPdfSumUncertaintyLabel,
      pagesPrefix: l10n.aiPdfSumPagesRefPrefix,
    );
  }

  String _resolveErrorMessage(AppLocalizations l10n, PdfSummaryState state) {
    if (state.errorCode == 'AUTH_REQUIRED') {
      return l10n.aiPdfSumAuthRequiredError;
    }
    if (state.errorCode == 'PDF_ENCRYPTED') {
      return l10n.aiPdfSumEncryptedError;
    }
    return state.errorMessage ?? l10n.aiPdfSumGenericError;
  }

  Future<void> _copyResult(AppLocalizations l10n, PdfSummaryResult result) async {
    final text = _formatResultText(l10n, result);
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l10n.aiPdfSumCopiedMessage)));
  }

  Future<void> _shareResult(AppLocalizations l10n, PdfSummaryResult result) {
    final text = _formatResultText(l10n, result);
    return SharePlus.instance.share(ShareParams(text: text));
  }

  Future<void> _exportTxt(AppLocalizations l10n, PdfSummaryResult result) async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      final outDir = Directory('${dir.path}/techhub_doclab_exports');
      if (!await outDir.exists()) {
        await outDir.create(recursive: true);
      }
      final safeBase = result.metadata.fileName
          .replaceAll(RegExp(r'\.pdf$', caseSensitive: false), '')
          .replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '_');
      final fileName =
          '${safeBase.isEmpty ? 'summary' : safeBase}_summary_${DateTime.now().millisecondsSinceEpoch}.txt';
      final file = File('${outDir.path}/$fileName');
      await file.writeAsString(_formatResultText(l10n, result));
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(l10n.aiPdfSumExportedMessage(file.path))),
        );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(l10n.aiPdfSumExportFailedMessage)),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = context.techHubColors;
    final state = ref.watch(pdfSummaryControllerProvider);
    final controller = ref.read(pdfSummaryControllerProvider.notifier);
    final isAuthenticated = ref.watch(
      authControllerProvider.select((s) => s.isAuthenticated),
    );

    final showStickyBar =
        isAuthenticated &&
        state.step != PdfSummaryStep.processing &&
        state.step != PdfSummaryStep.completed;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.aiPdfSumTitle)),
      body: SafeArea(
        child: !isAuthenticated
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: TechHubCard(
                    child: TechHubEmptyState(
                      icon: Icons.lock_person_outlined,
                      title: l10n.aiPdfSumSignInTitle,
                      subtitle: l10n.aiPdfSumSignInSubtitle,
                      actionLabel: l10n.aiPdfSumSignInAction,
                      onAction: () => context.push(
                        Uri(
                          path: AppRoutes.login,
                          queryParameters: {
                            'redirect': AppRoutes.aiDocumentLabPdfSummary,
                          },
                        ).toString(),
                      ),
                    ),
                  ),
                ),
              )
            : switch (state.step) {
                PdfSummaryStep.processing => PdfSummaryProcessingView(
                  fileName: state.selectedDocument?.fileName ?? '',
                  onCancel: controller.cancelProcessing,
                ),
                PdfSummaryStep.completed when state.result != null =>
                  PdfSummaryResultView(
                    result: state.result!,
                    onCopy: () => _copyResult(l10n, state.result!),
                    onShare: () => _shareResult(l10n, state.result!),
                    onExportTxt: () => _exportTxt(l10n, state.result!),
                    onNewSummary: controller.removeSelectedFile,
                  ),
                _ => ListView(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.screenHorizontal,
                    AppSpacing.sm,
                    AppSpacing.screenHorizontal,
                    AppSpacing.xxl,
                  ),
                  children: [
                    if (state.selectedDocument == null)
                      PdfUploadDropZoneCard(
                        isBusy: state.step == PdfSummaryStep.picking,
                        onPick: controller.pickPdf,
                      )
                    else
                      SelectedPdfInfoCard(
                        document: state.selectedDocument!,
                        isBusy: state.step == PdfSummaryStep.picking,
                        onReplace: controller.pickPdf,
                        onRemove: controller.removeSelectedFile,
                      ),
                    const SizedBox(height: AppSpacing.md),

                    // Summary Configuration trigger card
                    TechHubCard(
                      onTap: () async {
                        final updated = await showPdfSummaryConfigSheet(
                          context,
                          initialConfig: state.config,
                        );
                        if (updated != null && mounted) {
                          controller.updateConfig(updated);
                        }
                      },
                      child: Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: theme.colorScheme.primary.withValues(
                                alpha: 0.12,
                              ),
                              borderRadius: AppRadii.button,
                            ),
                            child: Icon(
                              Icons.tune_rounded,
                              color: theme.colorScheme.primary,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l10n.aiPdfSumConfigureAction,
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${pdfSummaryModeLabel(l10n, state.config.mode)} • '
                                  '${localeDisplayLabel(Locale(state.config.outputLanguageCode))}',
                                  style: theme.textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.chevron_right_rounded),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),

                    // Cancelled state banner
                    if (state.step == PdfSummaryStep.cancelled) ...[
                      TechHubCard(
                        backgroundColor: colors.surfaceVariant,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              Icons.cancel_outlined,
                              size: 20,
                              color: colors.warning,
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    l10n.aiPdfSumCancelledTitle,
                                    style: theme.textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    l10n.aiPdfSumCancelledSubtitle,
                                    style: theme.textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                    ],

                    // Error state banner with Retry
                    if (state.step == PdfSummaryStep.error) ...[
                      TechHubCard(
                        backgroundColor: theme.colorScheme.error.withValues(
                          alpha: 0.08,
                        ),
                        borderColor: theme.colorScheme.error.withValues(
                          alpha: 0.35,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(
                                  Icons.error_outline_rounded,
                                  size: 20,
                                  color: theme.colorScheme.error,
                                ),
                                const SizedBox(width: AppSpacing.sm),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        l10n.aiPdfSumErrorTitle,
                                        style: theme.textTheme.titleSmall
                                            ?.copyWith(
                                              color: theme.colorScheme.error,
                                              fontWeight: FontWeight.w700,
                                            ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        _resolveErrorMessage(l10n, state),
                                        style: theme.textTheme.bodySmall,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            if (state.canGenerate) ...[
                              const SizedBox(height: AppSpacing.sm),
                              Align(
                                alignment: Alignment.centerRight,
                                child: TextButton.icon(
                                  onPressed: () => controller.generateSummary(
                                    localizedToolName: l10n.aiPdfSumTitle,
                                  ),
                                  icon: const Icon(
                                    Icons.refresh_rounded,
                                    size: 18,
                                  ),
                                  label: Text(l10n.aiPdfSumRetryAction),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                    ],

                    // Explicit upload & privacy disclosure
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.shield_outlined,
                          size: 18,
                          color: colors.success,
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Expanded(
                          child: Text(
                            l10n.aiPdfSumUploadDisclosure,
                            style: theme.textTheme.bodySmall,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              },
      ),
      bottomNavigationBar: showStickyBar
          ? SafeArea(
              child: Container(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.screenHorizontal,
                  AppSpacing.sm,
                  AppSpacing.screenHorizontal,
                  AppSpacing.md,
                ),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface,
                  border: Border(top: BorderSide(color: colors.border)),
                ),
                child: _GradientPrimaryButton(
                  enabled: state.canGenerate,
                  label: l10n.aiPdfSumGenerateAction,
                  icon: Icons.auto_awesome_rounded,
                  onPressed: state.canGenerate
                      ? () => controller.generateSummary(
                          localizedToolName: l10n.aiPdfSumTitle,
                        )
                      : null,
                ),
              ),
            )
          : null,
    );
  }
}

class _GradientPrimaryButton extends StatelessWidget {
  const _GradientPrimaryButton({
    required this.enabled,
    required this.label,
    required this.icon,
    required this.onPressed,
  });

  final bool enabled;
  final String label;
  final IconData icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.techHubColors;

    return Semantics(
      button: true,
      enabled: enabled,
      label: label,
      child: Opacity(
        opacity: enabled ? 1.0 : 0.5,
        child: Material(
          color: Colors.transparent,
          borderRadius: AppRadii.button,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onPressed,
            child: Ink(
              height: AppSpacing.minTouchTarget + 4,
              decoration: BoxDecoration(
                borderRadius: AppRadii.button,
                gradient: enabled
                    ? const LinearGradient(
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                        colors: [AppColors.primary, AppColors.primaryLight],
                      )
                    : null,
                color: enabled ? null : colors.surfaceVariant,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    icon,
                    size: 18,
                    color: enabled ? Colors.white : colors.textSecondary,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Text(
                    label,
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: enabled ? Colors.white : colors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/features/ai_document_lab/domain/entities/pdf_summary_entities.dart';
import 'package:techhub_app/l10n/generated/app_localizations.dart';

/// Resolves localized label for a [PdfSummaryMode].
String pdfSummaryModeLabel(AppLocalizations l10n, PdfSummaryMode mode) {
  return switch (mode) {
    PdfSummaryMode.short => l10n.aiPdfSumModeShort,
    PdfSummaryMode.detailed => l10n.aiPdfSumModeDetailed,
    PdfSummaryMode.bulletPoints => l10n.aiPdfSumModeBullets,
    PdfSummaryMode.keyTakeaways => l10n.aiPdfSumModeTakeaways,
  };
}

/// Resolves display label for a locale code from existing supported locales.
String localeDisplayLabel(Locale locale) {
  return switch (locale.languageCode) {
    'bn' => 'বাংলা (BN)',
    'hi' => 'हिन्दी (HI)',
    'en' => 'English (EN)',
    _ => locale.languageCode.toUpperCase(),
  };
}

/// Compact bottom sheet for configuring summary style, output language, and
/// optional custom instruction. Uses [AppLocalizations.supportedLocales].
Future<PdfSummaryConfig?> showPdfSummaryConfigSheet(
  BuildContext context, {
  required PdfSummaryConfig initialConfig,
}) {
  return showModalBottomSheet<PdfSummaryConfig>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (_) => _PdfSummaryConfigSheet(initialConfig: initialConfig),
  );
}

class _PdfSummaryConfigSheet extends StatefulWidget {
  const _PdfSummaryConfigSheet({required this.initialConfig});

  final PdfSummaryConfig initialConfig;

  @override
  State<_PdfSummaryConfigSheet> createState() => _PdfSummaryConfigSheetState();
}

class _PdfSummaryConfigSheetState extends State<_PdfSummaryConfigSheet> {
  late PdfSummaryMode _mode;
  late String _languageCode;
  late TextEditingController _instructionController;

  @override
  void initState() {
    super.initState();
    _mode = widget.initialConfig.mode;
    _languageCode = widget.initialConfig.outputLanguageCode;
    _instructionController = TextEditingController(
      text: widget.initialConfig.customInstruction,
    );
  }

  @override
  void dispose() {
    _instructionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final supportedLocales = AppLocalizations.supportedLocales;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.lg,
          0,
          AppSpacing.lg,
          AppSpacing.lg + bottomInset,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.aiPdfSumConfigureTitle,
                style: theme.textTheme.titleLarge,
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                l10n.aiPdfSumModeLabel,
                style: theme.textTheme.titleSmall,
              ),
              const SizedBox(height: AppSpacing.xs),
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: [
                  for (final mode in PdfSummaryMode.values)
                    ChoiceChip(
                      label: Text(pdfSummaryModeLabel(l10n, mode)),
                      selected: _mode == mode,
                      onSelected: (_) => setState(() => _mode = mode),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                l10n.aiPdfSumLanguageLabel,
                style: theme.textTheme.titleSmall,
              ),
              const SizedBox(height: AppSpacing.xs),
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: [
                  for (final locale in supportedLocales)
                    ChoiceChip(
                      label: Text(localeDisplayLabel(locale)),
                      selected: _languageCode == locale.languageCode,
                      onSelected: (_) => setState(
                        () => _languageCode = locale.languageCode,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                l10n.aiPdfSumInstructionLabel,
                style: theme.textTheme.titleSmall,
              ),
              const SizedBox(height: AppSpacing.xs),
              TextField(
                controller: _instructionController,
                maxLength: PdfSummaryConfig.maxCustomInstructionLength,
                maxLines: 3,
                minLines: 2,
                textInputAction: TextInputAction.done,
                decoration: InputDecoration(
                  hintText: l10n.aiPdfSumInstructionHint,
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () {
                    Navigator.of(context).pop(
                      PdfSummaryConfig(
                        mode: _mode,
                        outputLanguageCode: _languageCode,
                        customInstruction: _instructionController.text.trim(),
                      ),
                    );
                  },
                  child: Text(l10n.aiPdfSumApplyConfigAction),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

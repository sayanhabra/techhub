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
import 'package:techhub_app/features/ai_document_lab/domain/entities/key_points_entities.dart';
import 'package:techhub_app/features/ai_document_lab/presentation/controllers/chat_pdf_controller.dart';
import 'package:techhub_app/features/ai_document_lab/presentation/controllers/key_points_controller.dart';
import 'package:techhub_app/features/ai_document_lab/presentation/widgets/key_points_widgets.dart';
import 'package:techhub_app/features/auth/presentation/controllers/auth_controller.dart';
import 'package:techhub_app/l10n/generated/app_localizations.dart';

/// Phase 14.4 Important Point Extractor screen inside AI Document Lab.
class AiKeyPointsScreen extends ConsumerStatefulWidget {
  const AiKeyPointsScreen({super.key});

  @override
  ConsumerState<AiKeyPointsScreen> createState() => _AiKeyPointsScreenState();
}

class _AiKeyPointsScreenState extends ConsumerState<AiKeyPointsScreen> {
  final TextEditingController _textController = TextEditingController();
  final TextEditingController _customController = TextEditingController();
  bool _initializedLocale = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initializedLocale) {
      _initializedLocale = true;
      final localeCode = Localizations.localeOf(context).languageCode;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        ref
            .read(keyPointsControllerProvider.notifier)
            .setOutputLanguageCode(localeCode);
      });
    }
  }

  @override
  void dispose() {
    _textController.dispose();
    _customController.dispose();
    super.dispose();
  }

  Future<void> _exportAndShare(ExtractPointsResult result) async {
    final text = result.toPlainTextReport();
    try {
      final dir = await getTemporaryDirectory();
      final file = File(
        '${dir.path}/techhub_key_points_${DateTime.now().millisecondsSinceEpoch}.txt',
      );
      await file.writeAsString(text);
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path)],
          text: text,
        ),
      );
    } catch (_) {
      await SharePlus.instance.share(ShareParams(text: text));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(keyPointsControllerProvider);
    final controller = ref.read(keyPointsControllerProvider.notifier);
    final isAuthenticated = ref.watch(
      authControllerProvider.select((s) => s.isAuthenticated),
    );
    final chatState = ref.watch(chatPdfControllerProvider);
    final activeSession = chatState.session;
    final recentSession = chatState.recentSession;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.aiKeyPtsTitle),
        actions: [
          if (state.step == KeyPointsStep.result && state.result != null) ...[
            IconButton(
              tooltip: l10n.aiKeyPtsCopyAll,
              onPressed: () {
                Clipboard.setData(
                  ClipboardData(text: state.result!.toPlainTextReport()),
                );
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(l10n.aiKeyPtsAllCopied),
                    duration: const Duration(seconds: 2),
                  ),
                );
              },
              icon: const Icon(Icons.copy_all_rounded),
            ),
            IconButton(
              tooltip: l10n.aiKeyPtsShare,
              onPressed: () => _exportAndShare(state.result!),
              icon: const Icon(Icons.share_outlined),
            ),
          ],
        ],
      ),
      body: switch (state.step) {
        KeyPointsStep.processing => Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CircularProgressIndicator(),
                const SizedBox(height: AppSpacing.lg),
                Text(
                  l10n.aiKeyPtsProcessing,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.lg),
                TextButton(
                  onPressed: controller.cancelActiveRequest,
                  child: Text(l10n.aiKeyPtsCancel),
                ),
              ],
            ),
          ),
        ),
        KeyPointsStep.result when state.result != null => _ResultView(
          result: state.result!,
          onNewExtraction: controller.backToEditor,
          onShare: () => _exportAndShare(state.result!),
        ),
        _ => _EditorView(
          state: state,
          isAuthenticated: isAuthenticated,
          textController: _textController,
          customController: _customController,
          availableSessionId: activeSession?.sessionId ?? recentSession?.sessionId,
          availableSessionName:
              activeSession?.fileName ?? recentSession?.fileName,
          onSignIn: () => context.push(AppRoutes.login),
          onInputTypeChanged: controller.setInputType,
          onPickPdf: controller.pickPdf,
          onRemovePdf: controller.removeSelectedPdf,
          onTextChanged: controller.setPastedText,
          onCustomChanged: controller.setCustomInstruction,
          onSelectSession: (id, name) => controller.selectExistingSession(
            sessionId: id,
            fileName: name,
          ),
          onToggleMode: controller.toggleMode,
          onLanguageChanged: controller.setOutputLanguageCode,
          onGenerate: controller.extractPoints,
        ),
      },
    );
  }
}

class _EditorView extends StatelessWidget {
  const _EditorView({
    required this.state,
    required this.isAuthenticated,
    required this.textController,
    required this.customController,
    required this.onSignIn,
    required this.onInputTypeChanged,
    required this.onPickPdf,
    required this.onRemovePdf,
    required this.onTextChanged,
    required this.onCustomChanged,
    required this.onSelectSession,
    required this.onToggleMode,
    required this.onLanguageChanged,
    required this.onGenerate,
    this.availableSessionId,
    this.availableSessionName,
  });

  final KeyPointsState state;
  final bool isAuthenticated;
  final TextEditingController textController;
  final TextEditingController customController;
  final String? availableSessionId;
  final String? availableSessionName;
  final VoidCallback onSignIn;
  final ValueChanged<ExtractionInputType> onInputTypeChanged;
  final VoidCallback onPickPdf;
  final VoidCallback onRemovePdf;
  final ValueChanged<String> onTextChanged;
  final ValueChanged<String> onCustomChanged;
  final void Function(String id, String name) onSelectSession;
  final ValueChanged<ExtractionMode> onToggleMode;
  final ValueChanged<String> onLanguageChanged;
  final VoidCallback onGenerate;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return SafeArea(
      child: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.md),
              children: [
                if (!isAuthenticated) ...[
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: colorScheme.secondaryContainer,
                      borderRadius: AppRadii.card,
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.lock_person_outlined),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(child: Text(l10n.aiKeyPtsSignInRequired)),
                        TextButton(
                          onPressed: onSignIn,
                          child: Text(l10n.signIn),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                ],
                if (state.errorMessage != null) ...[
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.sm),
                    decoration: BoxDecoration(
                      color: colorScheme.errorContainer,
                      borderRadius: BorderRadius.circular(AppRadii.md),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.error_outline_rounded,
                          size: 18,
                          color: colorScheme.onErrorContainer,
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Expanded(
                          child: Text(
                            state.errorMessage!,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colorScheme.onErrorContainer,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                ],
                Text(
                  l10n.aiKeyPtsInputTypeLabel,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                SegmentedButton<ExtractionInputType>(
                  segments: [
                    ButtonSegment(
                      value: ExtractionInputType.pdf,
                      icon: const Icon(Icons.picture_as_pdf_outlined, size: 18),
                      label: Text(l10n.aiKeyPtsInputPdf),
                    ),
                    ButtonSegment(
                      value: ExtractionInputType.text,
                      icon: const Icon(Icons.notes_rounded, size: 18),
                      label: Text(l10n.aiKeyPtsInputText),
                    ),
                    ButtonSegment(
                      value: ExtractionInputType.documentSession,
                      icon: const Icon(Icons.history_edu_outlined, size: 18),
                      label: Text(l10n.aiKeyPtsInputSession),
                    ),
                  ],
                  selected: {state.inputType},
                  onSelectionChanged: (sel) => onInputTypeChanged(sel.first),
                ),
                const SizedBox(height: AppSpacing.md),
                switch (state.inputType) {
                  ExtractionInputType.pdf => Container(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: colorScheme.surfaceContainerLow,
                      borderRadius: AppRadii.card,
                      border: Border.all(color: colorScheme.outlineVariant),
                    ),
                    child: state.selectedDocument == null
                        ? Column(
                            children: [
                              const Icon(
                                Icons.upload_file_rounded,
                                size: 32,
                                color: AppColors.primary,
                              ),
                              const SizedBox(height: AppSpacing.xs),
                              TextButton(
                                onPressed: onPickPdf,
                                child: Text(l10n.aiKeyPtsSelectPdf),
                              ),
                            ],
                          )
                        : Row(
                            children: [
                              const Icon(
                                Icons.picture_as_pdf_rounded,
                                color: AppColors.primary,
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      state.selectedDocument!.fileName,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: theme.textTheme.titleSmall,
                                    ),
                                    Text(
                                      [
                                        state.selectedDocument!.formattedSize,
                                        if (state.selectedDocument!.pageCount !=
                                            null)
                                          '${state.selectedDocument!.pageCount}p',
                                      ].join(' • '),
                                      style: theme.textTheme.bodySmall
                                          ?.copyWith(
                                            color: colorScheme.onSurfaceVariant,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                onPressed: onRemovePdf,
                                icon: const Icon(Icons.close_rounded),
                              ),
                            ],
                          ),
                  ),
                  ExtractionInputType.text => TextField(
                    controller: textController,
                    onChanged: onTextChanged,
                    minLines: 5,
                    maxLines: 10,
                    decoration: InputDecoration(
                      hintText: l10n.aiKeyPtsTextHint,
                      border: OutlineInputBorder(
                        borderRadius: AppRadii.card,
                      ),
                    ),
                  ),
                  ExtractionInputType.documentSession => Container(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: colorScheme.surfaceContainerLow,
                      borderRadius: AppRadii.card,
                      border: Border.all(color: colorScheme.outlineVariant),
                    ),
                    child: availableSessionId == null
                        ? Text(
                            l10n.aiKeyPtsNoActiveSession,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          )
                        : Row(
                            children: [
                              const Icon(
                                Icons.description_outlined,
                                color: AppColors.primary,
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              Expanded(
                                child: Text(
                                  availableSessionName ?? 'Document session',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              FilledButton.tonal(
                                onPressed: () => onSelectSession(
                                  availableSessionId!,
                                  availableSessionName ?? 'Document session',
                                ),
                                child: Text(
                                  state.selectedSessionId == availableSessionId
                                      ? l10n.aiKeyPtsSessionSelected
                                      : l10n.aiKeyPtsUseSession,
                                ),
                              ),
                            ],
                          ),
                  ),
                },
                const SizedBox(height: AppSpacing.lg),
                Text(
                  l10n.aiKeyPtsModesLabel,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                KeyPointsModeSelector(
                  selectedModes: state.selectedModes,
                  onToggle: onToggleMode,
                ),
                const SizedBox(height: AppSpacing.md),
                TextField(
                  controller: customController,
                  onChanged: onCustomChanged,
                  maxLines: 2,
                  decoration: InputDecoration(
                    labelText: l10n.aiKeyPtsCustomLabel,
                    hintText: l10n.aiKeyPtsCustomHint,
                    border: OutlineInputBorder(
                      borderRadius: AppRadii.card,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  l10n.aiKeyPtsLanguageLabel,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Wrap(
                  spacing: AppSpacing.xs,
                  children: const [
                    ('en', 'English'),
                    ('bn', 'বাংলা'),
                    ('hi', 'हिन्दी'),
                  ]
                      .map(
                        (pair) => ChoiceChip(
                          label: Text(pair.$2),
                          selected: state.outputLanguageCode == pair.$1,
                          onSelected: (_) => onLanguageChanged(pair.$1),
                        ),
                      )
                      .toList(growable: false),
                ),
                const SizedBox(height: AppSpacing.lg),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.xs,
              AppSpacing.md,
              AppSpacing.md,
            ),
            child: TechHubPrimaryButton(
              label: l10n.aiKeyPtsGenerateButton,
              onPressed: state.canGenerate ? onGenerate : null,
            ),
          ),
        ],
      ),
    );
  }
}

class _ResultView extends StatelessWidget {
  const _ResultView({
    required this.result,
    required this.onNewExtraction,
    required this.onShare,
  });

  final ExtractPointsResult result;
  final VoidCallback onNewExtraction;
  final VoidCallback onShare;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.08),
            borderRadius: AppRadii.card,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                result.source.sourceName,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                l10n.aiKeyPtsResultMeta(
                  result.totalItems,
                  result.categories.length,
                ),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              if (result.usage.isMock) ...[
                const SizedBox(height: AppSpacing.xs),
                Text(
                  l10n.aiKeyPtsMockBanner,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colorScheme.tertiary,
                  ),
                ),
              ],
            ],
          ),
        ),
        if (result.uncertaintyNotes != null &&
            result.uncertaintyNotes!.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.sm),
          Container(
            padding: const EdgeInsets.all(AppSpacing.sm),
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(AppRadii.md),
            ),
            child: Text(
              result.uncertaintyNotes!,
              style: theme.textTheme.bodySmall,
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.md),
        ...result.categories.map(
          (cat) => ExtractedCategorySectionCard(category: cat),
        ),
        const SizedBox(height: AppSpacing.md),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: onNewExtraction,
                icon: const Icon(Icons.tune_rounded),
                label: Text(l10n.aiKeyPtsEditAgain),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: FilledButton.icon(
                onPressed: onShare,
                icon: const Icon(Icons.share_outlined),
                label: Text(l10n.aiKeyPtsShare),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
      ],
    );
  }
}

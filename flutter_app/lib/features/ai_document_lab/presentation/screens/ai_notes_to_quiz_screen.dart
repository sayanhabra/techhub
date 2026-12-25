import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:techhub_app/core/constants/app_radii.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/network/api_exceptions.dart';
import 'package:techhub_app/core/routing/app_routes.dart';
import 'package:techhub_app/core/theme/app_colors.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/features/ai_document_lab/data/datasources/study_local_store.dart';
import 'package:techhub_app/features/ai_document_lab/domain/entities/pdf_summary_entities.dart';
import 'package:techhub_app/features/ai_document_lab/domain/entities/study_tools_entities.dart';
import 'package:techhub_app/features/ai_document_lab/presentation/controllers/pdf_summary_controller.dart';
import 'package:techhub_app/features/ai_document_lab/presentation/providers/document_lab_providers.dart';
import 'package:techhub_app/features/auth/presentation/controllers/auth_controller.dart';
import 'package:techhub_app/features/history/presentation/controllers/history_controller.dart';
import 'package:techhub_app/l10n/generated/app_localizations.dart';

/// Feature B (Study): AI Notes to Quiz (`/ai-document-lab/notes-to-quiz`).
class AiNotesToQuizScreen extends ConsumerStatefulWidget {
  const AiNotesToQuizScreen({super.key});

  @override
  ConsumerState<AiNotesToQuizScreen> createState() =>
      _AiNotesToQuizScreenState();
}

class _AiNotesToQuizScreenState extends ConsumerState<AiNotesToQuizScreen> {
  final _textC = TextEditingController();
  final _focusC = TextEditingController();
  int _count = 5;
  QuizDifficulty _difficulty = QuizDifficulty.medium;
  QuizQuestionType _qType = QuizQuestionType.multipleChoice;
  SelectedPdfDocument? _selectedPdf;
  bool _isLoading = false;
  String? _error;

  QuizSetResult? _quiz;
  bool _submitted = false;
  final Map<int, int> _selectedOptionIndices = {};
  final Map<int, String> _textAnswers = {};

  @override
  void dispose() {
    _textC.dispose();
    _focusC.dispose();
    super.dispose();
  }

  Future<void> _pickPdf() async {
    try {
      final picked = await ref
          .read(documentLabPdfFileServiceProvider)
          .pickPdfFiles(allowMultiple: false);
      if (picked.isEmpty || !mounted) return;
      final f = picked.first;
      setState(() {
        _selectedPdf = SelectedPdfDocument(
          filePath: f.path,
          fileName: f.name,
          fileSizeBytes: f.sizeBytes ?? 0,
        );
        _error = null;
      });
    } catch (_) {
      if (mounted) setState(() => _error = 'Unable to select PDF file.');
    }
  }

  Future<void> _generate() async {
    final l10n = AppLocalizations.of(context);
    if (!ref.read(authControllerProvider).isAuthenticated) {
      context.push(AppRoutes.login);
      return;
    }
    if (_selectedPdf == null && _textC.text.trim().isEmpty) {
      setState(() => _error = l10n.aiStudyInputRequired);
      return;
    }
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final quiz = await ref
          .read(documentLabRemoteDatasourceProvider)
          .generateStudyQuiz(
            questionCount: _count,
            difficulty: _difficulty,
            questionType: _qType,
            outputLanguageCode: Localizations.localeOf(context).languageCode,
            document: _selectedPdf,
            text: _selectedPdf == null ? _textC.text.trim() : null,
            topicFocus: _focusC.text.trim(),
          );
      if (!mounted) return;
      setState(() {
        _quiz = quiz;
        _submitted = false;
        _selectedOptionIndices.clear();
        _textAnswers.clear();
        _isLoading = false;
      });
      await ref
          .read(historyControllerProvider.notifier)
          .recordSuccess(
            slug: 'ai-doc-notes-to-quiz',
            toolName: 'AI Notes to Quiz',
            summary:
                '${quiz.title} — ${quiz.questions.length} question(s)',
          );
    } on DioException catch (err) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _error = err.error is ApiException
            ? (err.error! as ApiException).message
            : l10n.aiCareerGenericError;
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _error = l10n.aiCareerGenericError;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final ownerId = ref.watch(
      authControllerProvider.select((s) => s.user?.id ?? 'guest'),
    );
    final savedNotes = ref.read(studyLocalStoreProvider).loadNotes(ownerId);
    final quiz = _quiz;

    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.aiQuizTitle)),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(),
              const SizedBox(height: AppSpacing.md),
              Text(l10n.aiQuizProcessing),
            ],
          ),
        ),
      );
    }

    if (quiz != null) {
      final answeredCount =
          quiz.questions
              .asMap()
              .keys
              .where(
                (i) =>
                    _selectedOptionIndices.containsKey(i) ||
                    (_textAnswers[i]?.trim().isNotEmpty ?? false),
              )
              .length;
      final scoreCount = quiz.questions.asMap().entries.where((e) {
        final idx = e.key;
        final q = e.value;
        if (q.correctOptionIndex != null) {
          return _selectedOptionIndices[idx] == q.correctOptionIndex;
        }
        final userAns = (_textAnswers[idx] ?? '').trim().toLowerCase();
        return userAns.isNotEmpty && userAns == q.correctAnswer.trim().toLowerCase();
      }).length;

      return Scaffold(
        appBar: AppBar(
          title: Text(quiz.title),
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh_rounded),
              onPressed: () => setState(() {
                _submitted = false;
                _selectedOptionIndices.clear();
                _textAnswers.clear();
              }),
            ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            if (_submitted)
              Container(
                margin: const EdgeInsets.only(bottom: AppSpacing.md),
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: AppRadii.card,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$scoreCount / ${quiz.questions.length}',
                      style: theme.textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: AppColors.primary,
                      ),
                    ),
                    Text(quiz.disclaimer, style: theme.textTheme.bodySmall),
                  ],
                ),
              )
            else ...[
              LinearProgressIndicator(
                value: quiz.questions.isEmpty
                    ? 0
                    : answeredCount / quiz.questions.length,
              ),
              const SizedBox(height: AppSpacing.md),
            ],
            for (var i = 0; i < quiz.questions.length; i++) ...[
              _QuestionCard(
                index: i,
                question: quiz.questions[i],
                selectedIndex: _selectedOptionIndices[i],
                submitted: _submitted,
                onSelectOption: _submitted
                    ? null
                    : (optIdx) =>
                        setState(() => _selectedOptionIndices[i] = optIdx),
                onTextChanged: (val) => _textAnswers[i] = val,
              ),
              const SizedBox(height: AppSpacing.sm),
            ],
            const SizedBox(height: AppSpacing.md),
            if (!_submitted)
              TechHubPrimaryButton(
                label: l10n.aiQuizSubmit,
                onPressed: () => setState(() => _submitted = true),
              )
            else
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => setState(() {
                        _submitted = false;
                        _selectedOptionIndices.clear();
                        _textAnswers.clear();
                      }),
                      child: Text(l10n.aiQuizRetry),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: FilledButton(
                      onPressed: () => setState(() => _quiz = null),
                      child: Text(l10n.aiCareerStartOver),
                    ),
                  ),
                ],
              ),
          ],
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(l10n.aiQuizTitle)),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          if (_error != null) ...[
            Text(_error!, style: TextStyle(color: theme.colorScheme.error)),
            const SizedBox(height: AppSpacing.sm),
          ],
          OutlinedButton.icon(
            onPressed: _pickPdf,
            icon: const Icon(Icons.upload_file_rounded),
            label: Text(_selectedPdf?.fileName ?? l10n.aiCareerUploadPdf),
          ),
          if (savedNotes.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: 6,
              children: savedNotes
                  .take(4)
                  .map(
                    (n) => ActionChip(
                      label: Text(n.title),
                      onPressed: () {
                        _textC.text = n.toPlainText();
                        setState(() => _selectedPdf = null);
                      },
                    ),
                  )
                  .toList(growable: false),
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          TextField(
            controller: _textC,
            minLines: 4,
            maxLines: 8,
            decoration: InputDecoration(
              labelText: l10n.aiStudyPasteLabel,
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text('${l10n.aiQuizCountLabel}: $_count'),
          Slider(
            value: _count.toDouble(),
            min: 1,
            max: 15,
            divisions: 14,
            label: '$_count',
            onChanged: (v) => setState(() => _count = v.round()),
          ),
          Text(l10n.aiQuizDifficultyLabel, style: theme.textTheme.labelLarge),
          Wrap(
            spacing: 6,
            children: QuizDifficulty.values
                .map(
                  (d) => ChoiceChip(
                    label: Text(d.apiValue),
                    selected: _difficulty == d,
                    onSelected: (_) => setState(() => _difficulty = d),
                  ),
                )
                .toList(growable: false),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(l10n.aiQuizTypeLabel, style: theme.textTheme.labelLarge),
          Wrap(
            spacing: 6,
            children: QuizQuestionType.values
                .map(
                  (t) => ChoiceChip(
                    label: Text(t.apiValue.replaceAll('_', ' ')),
                    selected: _qType == t,
                    onSelected: (_) => setState(() => _qType = t),
                  ),
                )
                .toList(growable: false),
          ),
          const SizedBox(height: AppSpacing.md),
          TextField(
            controller: _focusC,
            decoration: InputDecoration(
              labelText: l10n.aiQuizFocusOptional,
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          TechHubPrimaryButton(
            label: l10n.aiQuizGenerateAction,
            onPressed: _generate,
          ),
        ],
      ),
    );
  }
}

class _QuestionCard extends StatelessWidget {
  const _QuestionCard({
    required this.index,
    required this.question,
    required this.submitted,
    required this.onTextChanged,
    this.selectedIndex,
    this.onSelectOption,
  });

  final int index;
  final QuizQuestionItem question;
  final int? selectedIndex;
  final bool submitted;
  final ValueChanged<int>? onSelectOption;
  final ValueChanged<String> onTextChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: AppRadii.card,
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Q${index + 1}. ${question.question}',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          if (question.options.isNotEmpty)
            ...question.options.asMap().entries.map((entry) {
              final optIdx = entry.key;
              final isSelected = selectedIndex == optIdx;
              final isCorrect = submitted && optIdx == question.correctOptionIndex;
              final isWrong = submitted && isSelected && !isCorrect;
              return Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: InkWell(
                  onTap: onSelectOption == null ? null : () => onSelectOption!(optIdx),
                  borderRadius: BorderRadius.circular(AppRadii.sm),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: isCorrect
                          ? const Color(0xFF0D9488).withValues(alpha: 0.14)
                          : isWrong
                          ? scheme.errorContainer
                          : isSelected
                          ? AppColors.primary.withValues(alpha: 0.12)
                          : scheme.surface,
                      borderRadius: BorderRadius.circular(AppRadii.sm),
                      border: Border.all(
                        color: isCorrect
                            ? const Color(0xFF0D9488)
                            : isWrong
                            ? scheme.error
                            : isSelected
                            ? AppColors.primary
                            : scheme.outlineVariant,
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(child: Text(entry.value)),
                      ],
                    ),
                  ),
                ),
              );
            })
          else
            TextField(
              enabled: !submitted,
              onChanged: onTextChanged,
              decoration: const InputDecoration(border: OutlineInputBorder()),
            ),
          if (submitted) ...[
            const SizedBox(height: 6),
            Text(
              'Answer: ${question.correctAnswer}',
              style: theme.textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            if (question.explanation.isNotEmpty)
              Text(question.explanation, style: theme.textTheme.bodySmall),
          ],
        ],
      ),
    );
  }
}

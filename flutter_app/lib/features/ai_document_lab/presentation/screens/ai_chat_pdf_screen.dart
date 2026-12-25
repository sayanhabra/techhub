import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:techhub_app/core/constants/app_radii.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/routing/app_routes.dart';
import 'package:techhub_app/core/theme/app_colors.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/features/ai_document_lab/domain/entities/chat_pdf_entities.dart';
import 'package:techhub_app/features/ai_document_lab/presentation/controllers/chat_pdf_controller.dart';
import 'package:techhub_app/features/ai_document_lab/presentation/widgets/chat_pdf_widgets.dart';
import 'package:techhub_app/features/auth/presentation/controllers/auth_controller.dart';
import 'package:techhub_app/l10n/generated/app_localizations.dart';

/// Phase 14.3 Chat with PDF screen inside the independent AI Document Lab module.
///
/// Separate from the general AI assistant. Uploads only after explicit user tap,
/// displays honest lexical retrieval metadata & mock banners when active, and
/// preserves conversation scroll position cleanly.
class AiChatPdfScreen extends ConsumerStatefulWidget {
  const AiChatPdfScreen({super.key});

  @override
  ConsumerState<AiChatPdfScreen> createState() => _AiChatPdfScreenState();
}

class _AiChatPdfScreenState extends ConsumerState<AiChatPdfScreen> {
  final TextEditingController _questionController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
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
            .read(chatPdfControllerProvider.notifier)
            .setOutputLanguageCode(localeCode);
      });
    }
  }

  @override
  void dispose() {
    _questionController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
      );
    });
  }

  void _handleSend([String? preset]) {
    final text = (preset ?? _questionController.text).trim();
    if (text.isEmpty) return;
    _questionController.clear();
    ref.read(chatPdfControllerProvider.notifier).sendMessage(text);
    _scrollToBottom();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(chatPdfControllerProvider);
    final controller = ref.read(chatPdfControllerProvider.notifier);
    final isAuthenticated = ref.watch(
      authControllerProvider.select((s) => s.isAuthenticated),
    );

    ref.listen<int>(
      chatPdfControllerProvider.select((s) => s.messages.length),
      (prev, next) {
        if (prev != null && next > prev) {
          _scrollToBottom();
        }
      },
    );

    final isChatting =
        state.step == ChatPdfStep.chatting && state.session != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.aiChatPdfTitle),
        actions: [
          if (isChatting && state.messages.isNotEmpty)
            IconButton(
              onPressed: controller.clearConversation,
              tooltip: l10n.aiChatPdfClearConversation,
              icon: const Icon(Icons.cleaning_services_outlined),
            ),
          if (isChatting || state.step == ChatPdfStep.expired)
            IconButton(
              onPressed: controller.startNewDocument,
              tooltip: l10n.aiChatPdfNewDocument,
              icon: const Icon(Icons.note_add_outlined),
            ),
        ],
      ),
      body: switch (state.step) {
        ChatPdfStep.processing => _ProcessingView(
          fileName: state.selectedDocument?.fileName,
          onCancel: controller.cancelActiveRequest,
        ),
        ChatPdfStep.chatting when state.session != null => Column(
          children: [
            ChatPdfSessionHeader(
              session: state.session!,
              isMock: state.hasMockMessages,
            ),
            if (state.errorMessage != null)
              _InlineErrorBanner(
                message: state.errorMessage!,
                onRetry: state.failedQuestion != null
                    ? controller.retryFailedQuestion
                    : null,
              ),
            Expanded(
              child: state.messages.isEmpty
                  ? SingleChildScrollView(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.aiChatPdfEmptyChatTitle,
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            l10n.aiChatPdfEmptyChatSubtitle,
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.onSurfaceVariant,
                                ),
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          ChatPdfSuggestedQuestions(
                            onSelect: (q) => _handleSend(q),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsets.all(AppSpacing.md),
                      itemCount: state.messages.length,
                      itemBuilder: (context, index) {
                        final msg = state.messages[index];
                        return ChatPdfMessageBubble(
                          message: msg,
                          onRetry: msg.isFailed
                              ? controller.retryFailedQuestion
                              : null,
                        );
                      },
                    ),
            ),
            ChatPdfComposer(
              controller: _questionController,
              isSending: state.isSending,
              onSend: _handleSend,
            ),
          ],
        ),
        _ => _SelectionView(
          state: state,
          isAuthenticated: isAuthenticated,
          onSignIn: () => context.push(AppRoutes.login),
          onPickPdf: controller.pickPdf,
          onRemovePdf: controller.clearSelectedDocument,
          onStartChat: controller.startSession,
          onRestoreSession: (id) => controller.restoreSession(id),
        ),
      },
    );
  }
}

class _SelectionView extends StatelessWidget {
  const _SelectionView({
    required this.state,
    required this.isAuthenticated,
    required this.onSignIn,
    required this.onPickPdf,
    required this.onRemovePdf,
    required this.onStartChat,
    required this.onRestoreSession,
  });

  final ChatPdfState state;
  final bool isAuthenticated;
  final VoidCallback onSignIn;
  final VoidCallback onPickPdf;
  final VoidCallback onRemovePdf;
  final VoidCallback onStartChat;
  final ValueChanged<String> onRestoreSession;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final hasFile = state.selectedDocument != null;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.08),
              borderRadius: AppRadii.card,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.question_answer_outlined,
                  size: 36,
                  color: AppColors.primary,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  l10n.aiChatPdfHeroTitle,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  l10n.aiChatPdfHeroSubtitle,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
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
                  Expanded(child: Text(l10n.aiChatPdfSignInRequired)),
                  TextButton(
                    onPressed: onSignIn,
                    child: Text(l10n.signIn),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
          ],
          if (state.recentSession != null && !hasFile) ...[
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerLow,
                borderRadius: AppRadii.card,
                border: Border.all(color: colorScheme.outlineVariant),
              ),
              child: Row(
                children: [
                  const Icon(Icons.history_rounded, color: AppColors.primary),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.aiChatPdfResumeSession,
                          style: theme.textTheme.labelMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          state.recentSession!.fileName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: () =>
                        onRestoreSession(state.recentSession!.sessionId),
                    child: Text(l10n.aiChatPdfResumeAction),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
          ],
          if (state.errorMessage != null) ...[
            _InlineErrorBanner(message: state.errorMessage!),
            const SizedBox(height: AppSpacing.md),
          ],
          if (hasFile) ...[
            ChatPdfSelectedFileCard(
              document: state.selectedDocument!,
              onReplace: onPickPdf,
              onRemove: onRemovePdf,
            ),
            const SizedBox(height: AppSpacing.lg),
            TechHubPrimaryButton(
              label: l10n.aiChatPdfStartButton,
              onPressed: state.selectedDocument!.isEncrypted
                  ? null
                  : onStartChat,
            ),
          ] else ...[
            TechHubPrimaryButton(
              label: l10n.aiChatPdfSelectButton,
              onPressed: state.step == ChatPdfStep.picking ? null : onPickPdf,
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          Text(
            l10n.aiChatPdfPrivacyNote,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _ProcessingView extends StatelessWidget {
  const _ProcessingView({
    required this.onCancel,
    this.fileName,
  });

  final String? fileName;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: AppSpacing.lg),
            Text(
              l10n.aiChatPdfProcessingTitle,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
            if (fileName != null) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                fileName!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.lg),
            TextButton(
              onPressed: onCancel,
              child: Text(l10n.aiChatPdfCancel),
            ),
          ],
        ),
      ),
    );
  }
}

class _InlineErrorBanner extends StatelessWidget {
  const _InlineErrorBanner({
    required this.message,
    this.onRetry,
  });

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      color: colorScheme.errorContainer,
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
              message,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: colorScheme.onErrorContainer,
              ),
            ),
          ),
          if (onRetry != null)
            TextButton(
              onPressed: onRetry,
              child: Text(l10n.aiChatPdfRetry),
            ),
        ],
      ),
    );
  }
}

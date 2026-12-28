import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:techhub_app/core/constants/app_radii.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/theme/app_colors.dart';
import 'package:techhub_app/core/theme/app_module_colors.dart';
import 'package:techhub_app/core/theme/app_shadows.dart';
import 'package:techhub_app/features/ai_document_lab/domain/entities/chat_pdf_entities.dart';
import 'package:techhub_app/features/ai_document_lab/domain/entities/pdf_summary_entities.dart';
import 'package:techhub_app/l10n/generated/app_localizations.dart';

/// Compact header card describing the selected PDF before upload.
class ChatPdfSelectedFileCard extends StatelessWidget {
  const ChatPdfSelectedFileCard({
    required this.document,
    required this.onReplace,
    required this.onRemove,
    super.key,
  });

  final SelectedPdfDocument document;
  final VoidCallback onReplace;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final colors = context.techHubColors;
    final docAccent = AppModuleColors.of(AppModule.documentLab);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: colors.elevatedSurface,
        borderRadius: AppRadii.card,
        border: Border.all(color: colors.border),
        boxShadow: AppShadows.card(theme.brightness),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: docAccent.iconBackground(theme.brightness),
                  borderRadius: BorderRadius.circular(AppRadii.md),
                ),
                child: Icon(
                  Icons.picture_as_pdf_rounded,
                  color: docAccent.primary,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      document.fileName,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      [
                        document.formattedSize,
                        if (document.pageCount != null)
                          '${document.pageCount} pages',
                      ].join(' • '),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (document.isEncrypted) ...[
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                Icon(
                  Icons.lock_outline_rounded,
                  size: 16,
                  color: colorScheme.error,
                ),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Text(
                    l10n.aiChatPdfEncryptedWarning,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.error,
                    ),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: AppSpacing.sm),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton.icon(
                onPressed: onRemove,
                icon: const Icon(Icons.close_rounded, size: 18),
                label: Text(l10n.aiChatPdfRemoveFile),
              ),
              const SizedBox(width: AppSpacing.xs),
              TextButton.icon(
                onPressed: onReplace,
                icon: const Icon(Icons.swap_horiz_rounded, size: 18),
                label: Text(l10n.aiChatPdfReplaceFile),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Active session banner displayed above the chat transcript.
class ChatPdfSessionHeader extends StatelessWidget {
  const ChatPdfSessionHeader({
    required this.session,
    required this.isMock,
    super.key,
  });

  final ChatPdfSession session;
  final bool isMock;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLow,
        border: Border(
          bottom: BorderSide(color: colorScheme.outlineVariant),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.description_outlined,
                size: 18,
                color: AppColors.primary,
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  session.fileName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Text(
                '${session.pageCount}p • ${session.formattedSize}',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          if (isMock) ...[
            const SizedBox(height: 4),
            Text(
              l10n.aiChatPdfMockBanner,
              style: theme.textTheme.labelSmall?.copyWith(
                color: colorScheme.tertiary,
              ),
            ),
          ],
          if (session.warnings.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              session.warnings.first,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelSmall?.copyWith(
                color: colorScheme.error,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Quick-action suggested prompt shortcuts (never represented as generated answers).
class ChatPdfSuggestedQuestions extends StatelessWidget {
  const ChatPdfSuggestedQuestions({
    required this.onSelect,
    super.key,
  });

  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final suggestions = <String>[
      l10n.aiChatPdfSuggestionAbout,
      l10n.aiChatPdfSuggestionSections,
      l10n.aiChatPdfSuggestionFindings,
      l10n.aiChatPdfSuggestionConclusions,
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.aiChatPdfSuggestionsLabel,
          style: theme.textTheme.labelMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: suggestions
              .map(
                (q) => ActionChip(
                  label: Text(q),
                  onPressed: () => onSelect(q),
                ),
              )
              .toList(growable: false),
        ),
      ],
    );
  }
}

/// Conversation bubble supporting source page references, copy, and retry.
class ChatPdfMessageBubble extends StatelessWidget {
  const ChatPdfMessageBubble({
    required this.message,
    this.onRetry,
    super.key,
  });

  final ChatPdfMessage message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final colors = context.techHubColors;
    final isUser = message.role == ChatPdfMessageRole.user;
    final timeLabel = DateFormat.Hm().format(message.createdAt.toLocal());

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * 0.84,
        ),
        child: Container(
          margin: const EdgeInsets.only(bottom: AppSpacing.sm),
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: isUser
                ? (message.isFailed
                      ? colorScheme.errorContainer
                      : AppColors.primary)
                : colors.elevatedSurface,
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(AppRadii.lg),
              topRight: const Radius.circular(AppRadii.lg),
              bottomLeft: Radius.circular(isUser ? AppRadii.lg : 4.0),
              bottomRight: Radius.circular(isUser ? 4.0 : AppRadii.lg),
            ),
            border: isUser ? null : Border.all(color: colors.border),
            boxShadow: isUser ? AppShadows.none : AppShadows.card(theme.brightness),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SelectableText(
                message.content,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: isUser
                      ? (message.isFailed
                            ? colorScheme.onErrorContainer
                            : Colors.white)
                      : colorScheme.onSurface,
                  height: 1.45,
                ),
              ),
              if (!isUser && message.insufficientContext) ...[
                const SizedBox(height: AppSpacing.xs),
                Row(
                  children: [
                    Icon(
                      Icons.info_outline_rounded,
                      size: 14,
                      color: colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        l10n.aiChatPdfInsufficientContext,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
              if (!isUser &&
                  (message.citedPages.isNotEmpty ||
                      message.sources.isNotEmpty)) ...[
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    if (message.citedPages.isNotEmpty)
                      ...message.citedPages.map(
                        (page) => Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.10),
                            borderRadius: AppRadii.chip,
                          ),
                          child: Text(
                            l10n.aiChatPdfPageRef(page),
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      )
                    else
                      ...message.sources.map(
                        (src) => Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: colorScheme.surfaceContainerHighest,
                            borderRadius: AppRadii.chip,
                          ),
                          child: Text(
                            src.pageLabel,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
              const SizedBox(height: AppSpacing.xs),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    timeLabel,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: isUser
                          ? (message.isFailed
                                ? colorScheme.onErrorContainer
                                : Colors.white70)
                          : colorScheme.onSurfaceVariant,
                    ),
                  ),
                  if (!isUser) ...[
                    const SizedBox(width: AppSpacing.sm),
                    InkWell(
                      onTap: () {
                        Clipboard.setData(ClipboardData(text: message.content));
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(l10n.aiChatPdfCopied),
                            duration: const Duration(seconds: 2),
                          ),
                        );
                      },
                      borderRadius: BorderRadius.circular(AppRadii.sm),
                      child: Padding(
                        padding: const EdgeInsets.all(2),
                        child: Icon(
                          Icons.copy_rounded,
                          size: 15,
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                  if (message.isFailed && onRetry != null) ...[
                    const SizedBox(width: AppSpacing.sm),
                    InkWell(
                      onTap: onRetry,
                      borderRadius: BorderRadius.circular(AppRadii.sm),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.refresh_rounded,
                            size: 15,
                            color: colorScheme.onErrorContainer,
                          ),
                          const SizedBox(width: 2),
                          Text(
                            l10n.aiChatPdfRetry,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: colorScheme.onErrorContainer,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Keyboard-aware message composer bar.
class ChatPdfComposer extends StatelessWidget {
  const ChatPdfComposer({
    required this.controller,
    required this.isSending,
    required this.onSend,
    super.key,
  });

  final TextEditingController controller;
  final bool isSending;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colorScheme = Theme.of(context).colorScheme;

    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.sm,
          AppSpacing.md,
          AppSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: colorScheme.surface,
          border: Border(
            top: BorderSide(color: colorScheme.outlineVariant),
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: TextField(
                controller: controller,
                enabled: !isSending,
                minLines: 1,
                maxLines: 4,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => onSend(),
                decoration: InputDecoration(
                  hintText: l10n.aiChatPdfInputHint,
                  border: OutlineInputBorder(
                    borderRadius: AppRadii.card,
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.sm,
                  ),
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            IconButton.filled(
              onPressed: isSending ? null : onSend,
              tooltip: l10n.aiChatPdfSend,
              icon: isSending
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.send_rounded),
            ),
          ],
        ),
      ),
    );
  }
}

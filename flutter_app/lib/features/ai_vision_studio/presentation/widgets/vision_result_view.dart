import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:techhub_app/core/constants/app_radii.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/theme/app_colors.dart';
import 'package:techhub_app/core/theme/app_module_colors.dart';
import 'package:techhub_app/core/theme/app_shadows.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/l10n/generated/app_localizations.dart';

/// Structured display section rendered inside [VisionResultView].
@immutable
class VisionResultSection {
  const VisionResultSection({required this.label, required this.body});
  final String label;
  final String body;
}

/// Shared result view for Phase 16.3 AI Vision Intelligence tools.
class VisionResultView extends StatelessWidget {
  const VisionResultView({
    super.key,
    required this.thumbnailPath,
    required this.sections,
    this.creditsUsed,
    this.remainingCredits,
    this.onShare,
    this.onSave,
    this.onRetry,
    this.followUpController,
    this.onSendFollowUp,
    this.isLoading = false,
    this.errorMessage,
  });

  final String? thumbnailPath;
  final List<VisionResultSection> sections;
  final int? creditsUsed;
  final int? remainingCredits;
  final ValueChanged<String>? onShare;
  final ValueChanged<String>? onSave;
  final VoidCallback? onRetry;
  final TextEditingController? followUpController;
  final VoidCallback? onSendFollowUp;
  final bool isLoading;
  final String? errorMessage;

  String get _combinedText =>
      sections.map((s) => '${s.label}\n${s.body}').join('\n\n');

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = context.techHubColors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (thumbnailPath != null) ...[
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: Image.file(
              File(thumbnailPath!),
              height: 150,
              width: double.infinity,
              fit: BoxFit.cover,
              semanticLabel: l10n.visionOriginalLabel,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        if (errorMessage != null && errorMessage!.trim().isNotEmpty) ...[
          TechHubCard(
            backgroundColor: theme.colorScheme.errorContainer,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  errorMessage!,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onErrorContainer,
                  ),
                ),
                if (onRetry != null) ...[
                  const SizedBox(height: AppSpacing.xs),
                  TextButton.icon(
                    onPressed: onRetry,
                    icon: const Icon(Icons.refresh),
                    label: Text(l10n.retry),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        if (isLoading)
          TechHubCard(
            backgroundColor: colors.elevatedSurface,
            borderColor: colors.border,
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TechHubSkeleton(height: 16, width: 140),
                SizedBox(height: AppSpacing.xs),
                TechHubSkeleton(height: 12),
                SizedBox(height: AppSpacing.xs),
                FractionallySizedBox(
                  widthFactor: 0.72,
                  child: TechHubSkeleton(height: 12),
                ),
              ],
            ),
          )
        else ...[
          for (final section in sections) ...[
            DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: AppRadii.card,
                boxShadow: AppShadows.card(theme.brightness),
              ),
              child: TechHubCard(
                backgroundColor: colors.elevatedSurface,
                borderColor: colors.border,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      section.label,
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: AppModuleColors.of(
                          AppModule.visionStudio,
                        ).primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    SelectableText(
                      section.body,
                      style: theme.textTheme.bodyMedium?.copyWith(height: 1.5),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
          if (creditsUsed != null || remainingCredits != null)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: Text(
                [
                  if (creditsUsed != null)
                    '${l10n.visionEstimateLabel}: $creditsUsed',
                  if (remainingCredits != null)
                    '${l10n.visionCreditsLabel}: $remainingCredits',
                ].join(' · '),
                style: theme.textTheme.labelMedium?.copyWith(
                  color: colors.textSecondary,
                ),
              ),
            ),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              FilledButton.tonalIcon(
                onPressed: () async {
                  await Clipboard.setData(ClipboardData(text: _combinedText));
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context)
                    ..hideCurrentSnackBar()
                    ..showSnackBar(
                      SnackBar(
                        content: Text(l10n.copiedToClipboard),
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                },
                icon: const Icon(Icons.copy_rounded, size: 18),
                label: Text(l10n.copyAction),
              ),
              if (onShare != null)
                OutlinedButton.icon(
                  onPressed: () => onShare!(_combinedText),
                  icon: const Icon(Icons.share_outlined, size: 18),
                  label: Text(l10n.shareAction),
                ),
              if (onSave != null)
                OutlinedButton.icon(
                  onPressed: () => onSave!(_combinedText),
                  icon: const Icon(Icons.bookmark_add_outlined, size: 18),
                  label: Text(l10n.writerSave),
                ),
              if (onRetry != null)
                TextButton.icon(
                  onPressed: onRetry,
                  icon: const Icon(Icons.refresh_rounded, size: 18),
                  label: Text(l10n.retry),
                ),
            ],
          ),
          if (followUpController != null && onSendFollowUp != null) ...[
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: followUpController,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => onSendFollowUp!(),
                    decoration: InputDecoration(
                      hintText: l10n.visionFollowUpHint,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                IconButton.filled(
                  tooltip: l10n.visionRunAction,
                  onPressed: onSendFollowUp,
                  icon: const Icon(Icons.send_rounded),
                ),
              ],
            ),
          ],
        ],
      ],
    );
  }
}

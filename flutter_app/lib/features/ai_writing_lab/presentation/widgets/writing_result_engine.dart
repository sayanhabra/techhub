import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:techhub_app/core/constants/app_radii.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/theme/app_colors.dart';
import 'package:techhub_app/core/theme/app_shadows.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/l10n/generated/app_localizations.dart';

/// Typed key-value section rendered inside [WritingResultEngine].
@immutable
class WritingResultField {
  const WritingResultField({required this.label, required this.value});
  final String label;
  final String value;
}

/// Reusable, JSON-free result engine for all 20 AI Writing Lab tools.
///
/// Supports title/subtitle, plain text/paragraphs, bullet lists, key-value
/// metadata, multiple selectable variations, before/after comparison, copy,
/// selectable text, regenerate, edit, share, and a save hook for Phase 15.9.
class WritingResultEngine extends StatefulWidget {
  const WritingResultEngine({
    super.key,
    required this.bodyText,
    this.title,
    this.subtitle,
    this.bullets = const <String>[],
    this.fields = const <WritingResultField>[],
    this.variations = const <String>[],
    this.beforeText,
    this.creditsUsed,
    this.remainingCredits,
    this.isTruncated = false,
    this.onRegenerate,
    this.onEdit,
    this.onShare,
    this.onSave,
    this.copiedMessage,
  });

  final String bodyText;
  final String? title;
  final String? subtitle;
  final List<String> bullets;
  final List<WritingResultField> fields;
  final List<String> variations;
  final String? beforeText;
  final int? creditsUsed;
  final int? remainingCredits;
  final bool isTruncated;
  final VoidCallback? onRegenerate;
  final ValueChanged<String>? onEdit;
  final ValueChanged<String>? onShare;
  final ValueChanged<String>? onSave;
  final String? copiedMessage;

  @override
  State<WritingResultEngine> createState() => _WritingResultEngineState();
}

class _WritingResultEngineState extends State<WritingResultEngine> {
  int _selectedVariation = 0;

  String get _activeText {
    if (widget.variations.isNotEmpty) {
      final index = _selectedVariation.clamp(0, widget.variations.length - 1);
      return widget.variations[index];
    }
    return widget.bodyText;
  }

  Future<void> _copyActiveText(BuildContext context) async {
    final l = AppLocalizations.of(context);
    await Clipboard.setData(ClipboardData(text: _activeText));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(widget.copiedMessage ?? l.copiedToClipboard),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = context.techHubColors;
    final activeText = _activeText;

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: AppRadii.card,
        boxShadow: AppShadows.card(theme.brightness),
      ),
      child: TechHubCard(
        backgroundColor: colors.elevatedSurface,
        borderColor: colors.border,
        padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (widget.title != null && widget.title!.trim().isNotEmpty) ...[
            SelectableText(
              widget.title!,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: AppSpacing.xxs),
          ],
          if (widget.subtitle != null &&
              widget.subtitle!.trim().isNotEmpty) ...[
            SelectableText(
              widget.subtitle!,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.textSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
          if (widget.isTruncated) ...[
            Container(
              padding: const EdgeInsets.all(AppSpacing.sm),
              margin: const EdgeInsets.only(bottom: AppSpacing.sm),
              decoration: BoxDecoration(
                color: colors.warning.withValues(alpha: 0.14),
                borderRadius: AppRadii.button,
                border: Border.all(
                  color: colors.warning.withValues(alpha: 0.4),
                ),
              ),
              child: Row(
                children: [
                  Icon(Icons.warning_amber_rounded, color: colors.warning),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Text(
                      l.writerReview,
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (widget.variations.length > 1) ...[
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                for (var i = 0; i < widget.variations.length; i++)
                  ChoiceChip(
                    label: Text('#${i + 1}'),
                    selected: _selectedVariation == i,
                    onSelected: (_) => setState(() => _selectedVariation = i),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
          if (widget.beforeText != null &&
              widget.beforeText!.trim().isNotEmpty) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.sm),
              margin: const EdgeInsets.only(bottom: AppSpacing.sm),
              decoration: BoxDecoration(
                color: colors.surfaceVariant,
                borderRadius: AppRadii.card,
                border: Border.all(color: colors.border),
              ),
              child: SelectableText(
                widget.beforeText!,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.textSecondary,
                ),
              ),
            ),
          ],
          SelectableText(
            activeText,
            style: theme.textTheme.bodyLarge?.copyWith(height: 1.6),
          ),
          if (widget.bullets.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            for (final bullet in widget.bullets)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '• ',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Expanded(
                      child: SelectableText(
                        bullet,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          height: 1.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
          if (widget.fields.isNotEmpty) ...[
            const Divider(height: AppSpacing.lg),
            for (final field in widget.fields)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 112,
                      child: Text(
                        field.label,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Expanded(
                      child: SelectableText(
                        field.value,
                        style: theme.textTheme.bodyMedium,
                      ),
                    ),
                  ],
                ),
              ),
          ],
          if (widget.creditsUsed != null ||
              widget.remainingCredits != null) ...[
            const Divider(height: AppSpacing.lg),
            Wrap(
              spacing: AppSpacing.md,
              runSpacing: AppSpacing.xs,
              children: [
                if (widget.creditsUsed != null)
                  Text(
                    '${l.writerCost}: ${widget.creditsUsed}',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                if (widget.remainingCredits != null)
                  Text(
                    '${l.writingBalance}: ${widget.remainingCredits}',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
              ],
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              FilledButton.tonalIcon(
                onPressed: () => _copyActiveText(context),
                icon: const Icon(Icons.copy_rounded, size: 18),
                label: Text(l.copyAction),
              ),
              if (widget.onShare != null)
                OutlinedButton.icon(
                  onPressed: () => widget.onShare!(activeText),
                  icon: const Icon(Icons.share_outlined, size: 18),
                  label: Text(l.shareAction),
                ),
              if (widget.onEdit != null)
                OutlinedButton.icon(
                  onPressed: () => widget.onEdit!(activeText),
                  icon: const Icon(Icons.edit_outlined, size: 18),
                  label: Text(l.writerEdit),
                ),
              if (widget.onSave != null)
                OutlinedButton.icon(
                  onPressed: () => widget.onSave!(activeText),
                  icon: const Icon(Icons.bookmark_add_outlined, size: 18),
                  label: Text(l.writerSave),
                ),
              if (widget.onRegenerate != null)
                TextButton.icon(
                  onPressed: widget.onRegenerate,
                  icon: const Icon(Icons.refresh_rounded, size: 18),
                  label: Text(l.writerRetry),
                ),
            ],
          ),
        ],
      ),
      ),
    );
  }
}

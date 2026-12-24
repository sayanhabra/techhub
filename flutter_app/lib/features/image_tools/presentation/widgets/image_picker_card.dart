import 'package:flutter/material.dart';
import 'package:techhub_app/core/constants/app_radii.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/theme/app_colors.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/techhub_icons/app_icons.dart';
import 'package:techhub_app/techhub_icons/techhub_icon.dart';

/// Reusable image selection card supporting single or batch picking.
class ImagePickerCard extends StatelessWidget {
  const ImagePickerCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.onPickSingle,
    this.onPickMultiple,
    this.singleActionLabel = 'Pick Image',
    this.multipleActionLabel = 'Pick Multiple',
    this.supportedFormatsNote,
    this.isBusy = false,
  });

  final String title;
  final String subtitle;
  final VoidCallback? onPickSingle;
  final VoidCallback? onPickMultiple;
  final String singleActionLabel;
  final String multipleActionLabel;
  final String? supportedFormatsNote;
  final bool isBusy;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.techHubColors;

    return TechHubCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              color: colors.surfaceVariant,
              borderRadius: AppRadii.input,
              border: Border.all(color: colors.border),
            ),
            child: Column(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: TechHubIcon(
                    AppIcons.images,
                    size: 26,
                    color: theme.colorScheme.primary,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  title,
                  style: theme.textTheme.titleMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  subtitle,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.textSecondary,
                  ),
                  textAlign: TextAlign.center,
                ),
                if (supportedFormatsNote != null) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    supportedFormatsNote!,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: colors.textSecondary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          if (onPickMultiple != null)
            LayoutBuilder(
              builder: (context, constraints) {
                final primaryBtn = TechHubPrimaryButton(
                  label: singleActionLabel,
                  svgIcon: AppIcons.images,
                  isLoading: isBusy,
                  isExpanded: true,
                  onPressed: isBusy ? null : onPickSingle,
                );
                final multiBtn = TechHubSecondaryButton(
                  label: multipleActionLabel,
                  svgIcon: AppIcons.add,
                  isExpanded: true,
                  onPressed: isBusy ? null : onPickMultiple,
                );
                if (constraints.maxWidth < 340) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      primaryBtn,
                      const SizedBox(height: AppSpacing.xs),
                      multiBtn,
                    ],
                  );
                }
                return Row(
                  children: [
                    Expanded(child: primaryBtn),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(child: multiBtn),
                  ],
                );
              },
            )
          else
            TechHubPrimaryButton(
              label: singleActionLabel,
              svgIcon: AppIcons.images,
              isLoading: isBusy,
              isExpanded: true,
              onPressed: isBusy ? null : onPickSingle,
            ),
        ],
      ),
    );
  }
}

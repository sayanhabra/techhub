import 'dart:io';

import 'package:flutter/material.dart';
import 'package:techhub_app/core/constants/app_radii.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/theme/app_colors.dart';
import 'package:techhub_app/core/theme/app_module_colors.dart';
import 'package:techhub_app/core/theme/app_shadows.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/features/ai_vision_studio/domain/models/vision_image_input.dart';
import 'package:techhub_app/l10n/generated/app_localizations.dart';

/// Reusable image input workspace shared by all AI Vision Studio tools.
///
/// Never uploads automatically — callers trigger AI requests explicitly only
/// after a user action.
class VisionImageInputWorkspace extends StatelessWidget {
  const VisionImageInputWorkspace({
    super.key,
    required this.images,
    required this.onPickGallery,
    required this.onTakePhoto,
    required this.onRemove,
    this.onReplace,
    this.isLoading = false,
    this.errorMessage,
    this.allowMultiple = false,
  });

  final List<VisionImageInput> images;
  final VoidCallback onPickGallery;
  final VoidCallback onTakePhoto;
  final ValueChanged<VisionImageInput> onRemove;
  final ValueChanged<VisionImageInput>? onReplace;
  final bool isLoading;
  final String? errorMessage;
  final bool allowMultiple;

  String _formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = context.techHubColors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (errorMessage != null && errorMessage!.trim().isNotEmpty) ...[
          TechHubCard(
            backgroundColor: theme.colorScheme.errorContainer,
            padding: const EdgeInsets.all(AppSpacing.sm),
            child: Row(
              children: [
                Icon(Icons.error_outline, color: theme.colorScheme.error),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Text(
                    errorMessage!,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onErrorContainer,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        if (isLoading)
          TechHubCard(
            child: Row(
              children: [
                const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(child: Text(l10n.visionProcessingImage)),
              ],
            ),
          )
        else if (images.isEmpty)
          DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: AppRadii.largeCard,
              boxShadow: AppShadows.card(theme.brightness),
            ),
            child: TechHubCard(
              backgroundColor: colors.elevatedSurface,
              borderColor: AppModuleColors.of(
                AppModule.visionStudio,
              ).border(theme.brightness),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 64,
                      height: 64,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: AppModuleColors.of(
                          AppModule.visionStudio,
                        ).iconBackground(theme.brightness),
                        borderRadius: AppRadii.card,
                      ),
                      child: Icon(
                        Icons.add_photo_alternate_outlined,
                        size: 32,
                        color: AppModuleColors.of(
                          AppModule.visionStudio,
                        ).primary,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: [
                      FilledButton.icon(
                        onPressed: onPickGallery,
                        icon: const Icon(Icons.photo_library_outlined),
                        label: Text(l10n.visionPickGallery),
                      ),
                      OutlinedButton.icon(
                        onPressed: onTakePhoto,
                        icon: const Icon(Icons.camera_alt_outlined),
                        label: Text(l10n.visionTakePhoto),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          )
        else
          for (final image in images) ...[
            DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: AppRadii.card,
                boxShadow: AppShadows.card(theme.brightness),
              ),
              child: TechHubCard(
                backgroundColor: colors.elevatedSurface,
                borderColor: colors.border,
                padding: const EdgeInsets.all(AppSpacing.sm),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius: AppRadii.button,
                      child: Image.file(
                        File(image.processedPath),
                        height: 180,
                        width: double.infinity,
                        fit: BoxFit.cover,
                      ),
                    ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    image.fileName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${image.dimensionsLabel} · '
                    '${l10n.visionOriginalSize}: ${_formatBytes(image.originalSizeBytes)} · '
                    '${l10n.visionOptimizedSize}: ${_formatBytes(image.processedSizeBytes)}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Wrap(
                    spacing: AppSpacing.xs,
                    children: [
                      if (onReplace != null)
                        TextButton.icon(
                          onPressed: () => onReplace!(image),
                          icon: const Icon(Icons.swap_horiz, size: 18),
                          label: Text(l10n.visionReplaceImage),
                        ),
                      TextButton.icon(
                        onPressed: () => onRemove(image),
                        icon: const Icon(Icons.delete_outline, size: 18),
                        label: Text(l10n.visionRemoveImage),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
        if (allowMultiple && images.isNotEmpty && !isLoading) ...[
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            children: [
              OutlinedButton.icon(
                onPressed: onPickGallery,
                icon: const Icon(Icons.add_photo_alternate_outlined, size: 18),
                label: Text(l10n.visionPickGallery),
              ),
              OutlinedButton.icon(
                onPressed: onTakePhoto,
                icon: const Icon(Icons.camera_alt_outlined, size: 18),
                label: Text(l10n.visionTakePhoto),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.privacy_tip_outlined,
              size: 16,
              color: colors.textSecondary,
            ),
            const SizedBox(width: AppSpacing.xs),
            Expanded(
              child: Text(
                l10n.visionPrivacyNotice,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.textSecondary,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:techhub_app/core/constants/app_radii.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/theme/app_colors.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/features/image_tools/domain/models/image_file_model.dart';
import 'package:techhub_app/features/image_tools/presentation/utils/image_file_size_formatter.dart';
import 'package:techhub_app/techhub_icons/app_icons.dart';
import 'package:techhub_app/techhub_icons/techhub_icon.dart';

/// Displays the currently selected image(s) with low-memory thumbnails and actions.
class ImageSelectionList extends StatelessWidget {
  const ImageSelectionList({
    super.key,
    required this.images,
    this.isLocked = false,
    this.onRemoveAt,
    this.onTapItem,
    this.onClearAll,
  });

  final List<ImageFileModel> images;
  final bool isLocked;
  final ValueChanged<int>? onRemoveAt;
  final ValueChanged<int>? onTapItem;
  final VoidCallback? onClearAll;

  @override
  Widget build(BuildContext context) {
    if (images.isEmpty) return const SizedBox.shrink();

    final theme = Theme.of(context);
    final colors = context.techHubColors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                images.length == 1
                    ? 'Selected image'
                    : 'Selected images (${images.length})',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            if (onClearAll != null && images.length > 1)
              TextButton(
                onPressed: isLocked ? null : onClearAll,
                child: const Text('Clear all'),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        for (var i = 0; i < images.length; i++) ...[
          _ImageSelectionRow(
            image: images[i],
            colors: colors,
            isLocked: isLocked,
            onTap: onTapItem == null ? null : () => onTapItem!(i),
            onRemove: onRemoveAt == null ? null : () => onRemoveAt!(i),
          ),
          if (i < images.length - 1) const SizedBox(height: AppSpacing.xs),
        ],
      ],
    );
  }
}

class _ImageSelectionRow extends StatelessWidget {
  const _ImageSelectionRow({
    required this.image,
    required this.colors,
    required this.isLocked,
    this.onTap,
    this.onRemove,
  });

  final ImageFileModel image;
  final TechHubPalette colors;
  final bool isLocked;
  final VoidCallback? onTap;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final meta = image.metadata;
    final detailParts = <String>[
      image.format.label,
      ImageFileSizeFormatter.formatBytes(image.fileSizeBytes),
      if (meta != null) '${meta.width} × ${meta.height} px',
      if (meta?.isAnimated == true) 'Animated',
    ];

    return TechHubCard(
      padding: const EdgeInsets.all(AppSpacing.sm),
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: colors.surfaceVariant,
              borderRadius: AppRadii.input,
            ),
            clipBehavior: Clip.antiAlias,
            child: Image.file(
              File(image.filePath),
              width: 52,
              height: 52,
              cacheWidth: 180,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => Center(
                child: Icon(
                  Icons.broken_image_outlined,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  image.fileName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  detailParts.join(' • '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          if (onRemove != null)
            IconButton(
              tooltip: 'Remove image',
              onPressed: isLocked ? null : onRemove,
              icon: TechHubIcon(
                AppIcons.delete,
                size: 18,
                color: theme.colorScheme.error,
              ),
            ),
        ],
      ),
    );
  }
}

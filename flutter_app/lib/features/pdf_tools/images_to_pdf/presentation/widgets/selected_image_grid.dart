import 'package:flutter/material.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/features/pdf_tools/images_to_pdf/domain/models/selected_image_model.dart';
import 'package:techhub_app/features/pdf_tools/images_to_pdf/presentation/widgets/image_preview_card.dart';
import 'package:techhub_app/techhub_icons/app_icons.dart';

/// Drag-and-drop reorderable list of selected images matching final PDF page order.
class SelectedImageGrid extends StatelessWidget {
  const SelectedImageGrid({
    super.key,
    required this.images,
    required this.isLocked,
    required this.onReorder,
    required this.onRemove,
  });

  final List<SelectedImageModel> images;
  final bool isLocked;
  final void Function(int oldIndex, int newIndex) onReorder;
  final void Function(String id) onRemove;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (images.isEmpty) {
      return const TechHubCard(
        child: TechHubEmptyState(
          icon: Icons.picture_as_pdf_rounded,
          svgIcon: AppIcons.imageToPdf,
          illustration: AppIllustrations.imageToPdf,
          title: 'No images added yet',
          subtitle:
              'Tap Add Images above to pick photos and arrange your PDF pages.',
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.xs),
          child: Row(
            children: [
              Expanded(
                child: Text('Page Order', style: theme.textTheme.titleSmall),
              ),
              Text('Drag handles to reorder', style: theme.textTheme.bodySmall),
            ],
          ),
        ),
        ReorderableListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          buildDefaultDragHandles: false,
          itemCount: images.length,
          onReorderItem: onReorder,
          itemBuilder: (context, index) {
            final item = images[index];
            return ImagePreviewCard(
              key: ValueKey(item.id),
              image: item,
              index: index,
              isLocked: isLocked,
              onRemove: () => onRemove(item.id),
            );
          },
        ),
      ],
    );
  }
}

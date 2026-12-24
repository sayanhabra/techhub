import 'package:flutter/material.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/theme/app_colors.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/features/image_tools/domain/models/image_file_model.dart';
import 'package:techhub_app/features/image_tools/domain/models/image_metadata_model.dart';
import 'package:techhub_app/features/image_tools/presentation/utils/image_dimension_utils.dart';
import 'package:techhub_app/features/image_tools/presentation/utils/image_file_size_formatter.dart';
import 'package:techhub_app/features/image_tools/presentation/utils/image_orientation_utils.dart';

/// Displays extracted real metadata for an image file.
class ImageMetadataCard extends StatelessWidget {
  const ImageMetadataCard({
    super.key,
    required this.file,
    this.metadataOverride,
    this.title = 'Image details',
  });

  final ImageFileModel file;
  final ImageMetadataModel? metadataOverride;
  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.techHubColors;
    final meta = metadataOverride ?? file.metadata;

    return TechHubCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: theme.textTheme.titleMedium),
          const SizedBox(height: AppSpacing.xs),
          Divider(color: colors.border),
          const SizedBox(height: AppSpacing.xs),
          _MetaRow(label: 'File name', value: file.fileName),
          _MetaRow(label: 'Format', value: file.format.label),
          _MetaRow(
            label: 'File size',
            value: ImageFileSizeFormatter.formatBytes(
              meta?.fileSizeBytes ?? file.fileSizeBytes,
            ),
          ),
          if (meta != null) ...[
            _MetaRow(
              label: 'Dimensions',
              value: '${meta.width} × ${meta.height} px',
            ),
            _MetaRow(
              label: 'Aspect ratio',
              value: ImageDimensionUtils.formatAspectRatio(
                meta.width,
                meta.height,
              ),
            ),
            _MetaRow(
              label: 'Orientation',
              value: meta.dimensions.orientation.label,
            ),
            _MetaRow(label: 'MIME type', value: meta.mimeType),
            _MetaRow(
              label: 'Transparency',
              value: meta.hasTransparency == true
                  ? 'Yes (alpha channel)'
                  : (meta.supportsTransparency
                        ? 'Supported (opaque)'
                        : 'Not supported'),
            ),
            if (meta.exifOrientation != null)
              _MetaRow(
                label: 'EXIF orientation',
                value: ImageOrientationUtils.describeExifOrientation(
                  meta.exifOrientation,
                ),
              ),
            if (meta.frameCount != null)
              _MetaRow(
                label: 'Frames',
                value: meta.isAnimated
                    ? '${meta.frameCount} (animated)'
                    : '${meta.frameCount}',
              ),
            if (meta.modifiedAt != null)
              _MetaRow(
                label: 'Modified',
                value: _formatTimestamp(meta.modifiedAt!),
              ),
          ],
        ],
      ),
    );
  }

  String _formatTimestamp(DateTime dt) {
    final local = dt.toLocal();
    final y = local.year.toString().padLeft(4, '0');
    final m = local.month.toString().padLeft(2, '0');
    final d = local.day.toString().padLeft(2, '0');
    final hh = local.hour.toString().padLeft(2, '0');
    final mm = local.minute.toString().padLeft(2, '0');
    return '$y-$m-$d $hh:$mm';
  }
}

class _MetaRow extends StatelessWidget {
  const _MetaRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.techHubColors;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxs + 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.textSecondary,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            flex: 3,
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: theme.textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

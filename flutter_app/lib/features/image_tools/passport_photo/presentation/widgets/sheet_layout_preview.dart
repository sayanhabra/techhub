import 'package:flutter/material.dart';
import 'package:techhub_app/core/constants/app_radii.dart';
import 'package:techhub_app/core/theme/app_colors.dart';
import 'package:techhub_app/features/image_tools/passport_photo/domain/models/passport_sheet_config.dart';

/// Live scaled vector preview of a printable passport photo sheet layout.
class SheetLayoutPreview extends StatelessWidget {
  const SheetLayoutPreview({
    super.key,
    required this.layout,
    required this.drawCutGuides,
    this.height = 220,
  });

  final SheetGridLayout layout;
  final bool drawCutGuides;
  final double height;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.techHubColors;

    return Container(
      height: height,
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surfaceVariant,
        borderRadius: AppRadii.input,
        border: Border.all(color: colors.border),
      ),
      child: layout.isValid
          ? Center(
              child: AspectRatio(
                aspectRatio: layout.sheetWidthPx / layout.sheetHeightPx,
                child: CustomPaint(
                  painter: _SheetPainter(
                    layout: layout,
                    drawCutGuides: drawCutGuides,
                    slotColor: theme.colorScheme.primary.withValues(alpha: 0.2),
                    borderColor: theme.colorScheme.primary,
                  ),
                ),
              ),
            )
          : Center(
              child: Text(
                'Selected photo size or margins do not fit on this sheet.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.error,
                ),
                textAlign: TextAlign.center,
              ),
            ),
    );
  }
}

class _SheetPainter extends CustomPainter {
  const _SheetPainter({
    required this.layout,
    required this.drawCutGuides,
    required this.slotColor,
    required this.borderColor,
  });

  final SheetGridLayout layout;
  final bool drawCutGuides;
  final Color slotColor;
  final Color borderColor;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = Colors.white);
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..color = Colors.grey.shade400
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );

    final scaleX = size.width / layout.sheetWidthPx;
    final scaleY = size.height / layout.sheetHeightPx;
    final fillPaint = Paint()..color = slotColor;
    final strokePaint = Paint()
      ..color = drawCutGuides ? Colors.grey.shade500 : borderColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = drawCutGuides ? 1 : 0.8;

    for (var i = 0; i < layout.placedCount; i++) {
      final r = i ~/ layout.columns;
      final c = i % layout.columns;
      final left =
          (layout.marginPx + c * (layout.photoWidthPx + layout.spacingPx)) *
          scaleX;
      final top =
          (layout.marginPx + r * (layout.photoHeightPx + layout.spacingPx)) *
          scaleY;
      final w = layout.photoWidthPx * scaleX;
      final h = layout.photoHeightPx * scaleY;
      final rect = Rect.fromLTWH(left, top, w, h);
      canvas.drawRect(rect, fillPaint);
      canvas.drawRect(rect, strokePaint);
    }
  }

  @override
  bool shouldRepaint(covariant _SheetPainter oldDelegate) {
    return oldDelegate.layout.placedCount != layout.placedCount ||
        oldDelegate.layout.columns != layout.columns ||
        oldDelegate.layout.rows != layout.rows ||
        oldDelegate.layout.marginPx != layout.marginPx ||
        oldDelegate.layout.spacingPx != layout.spacingPx ||
        oldDelegate.drawCutGuides != drawCutGuides;
  }
}

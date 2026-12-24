import 'dart:io';

import 'package:flutter/material.dart';
import 'package:techhub_app/core/constants/app_radii.dart';
import 'package:techhub_app/core/theme/app_colors.dart';

/// Renders a theme-aware transparency checkerboard behind an image file preview.
class CheckerboardPreview extends StatelessWidget {
  const CheckerboardPreview({
    super.key,
    required this.filePath,
    this.height = 240,
    this.cacheWidth = 900,
    this.badgeText,
  });

  final String filePath;
  final double height;
  final int cacheWidth;
  final String? badgeText;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final colors = context.techHubColors;

    return Container(
      height: height,
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: AppRadii.input,
        border: Border.all(color: colors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        fit: StackFit.expand,
        children: [
          CustomPaint(
            painter: _CheckerboardPainter(
              lightTile: isDark
                  ? const Color(0xFF2D3748)
                  : const Color(0xFFF8FAFC),
              darkTile: isDark
                  ? const Color(0xFF1F2937)
                  : const Color(0xFFE2E8F0),
            ),
          ),
          Image.file(
            File(filePath),
            cacheWidth: cacheWidth,
            fit: BoxFit.contain,
            errorBuilder: (_, _, _) => Center(
              child: Icon(
                Icons.broken_image_outlined,
                size: 32,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          if (badgeText != null)
            Positioned(
              left: 8,
              top: 8,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary,
                  borderRadius: AppRadii.chip,
                ),
                child: Text(
                  badgeText!,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _CheckerboardPainter extends CustomPainter {
  const _CheckerboardPainter({
    required this.lightTile,
    required this.darkTile,
  });

  final Color lightTile;
  final Color darkTile;

  static const double _tileSize = 14;

  @override
  void paint(Canvas canvas, Size size) {
    final lightPaint = Paint()..color = lightTile;
    final darkPaint = Paint()..color = darkTile;

    final cols = (size.width / _tileSize).ceil();
    final rows = (size.height / _tileSize).ceil();

    for (var r = 0; r < rows; r++) {
      for (var c = 0; c < cols; c++) {
        final isLight = (r + c).isEven;
        canvas.drawRect(
          Rect.fromLTWH(c * _tileSize, r * _tileSize, _tileSize, _tileSize),
          isLight ? lightPaint : darkPaint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _CheckerboardPainter oldDelegate) {
    return oldDelegate.lightTile != lightTile ||
        oldDelegate.darkTile != darkTile;
  }
}

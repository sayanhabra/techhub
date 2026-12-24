import 'dart:io';

import 'package:flutter/material.dart';
import 'package:techhub_app/core/constants/app_radii.dart';
import 'package:techhub_app/core/theme/app_colors.dart';
import 'package:techhub_app/features/image_tools/crop/domain/models/image_crop_config.dart';
import 'package:techhub_app/features/image_tools/crop/domain/models/normalized_crop_rect.dart';

enum _CropDragMode { none, move, topLeft, topRight, bottomLeft, bottomRight }

/// Interactive GPU-preview crop, rotate & flip canvas.
///
/// Renders zero-latency visual transforms (`RotatedBox` -> `Transform.flip`)
/// matching the exact isolate processing order without re-encoding pixels
/// during UI interactions.
class InteractiveCropCanvas extends StatefulWidget {
  const InteractiveCropCanvas({
    super.key,
    required this.filePath,
    required this.imageWidth,
    required this.imageHeight,
    required this.config,
    required this.onCropRectChanged,
    this.height = 320,
  });

  final String filePath;
  final int imageWidth;
  final int imageHeight;
  final ImageCropConfig config;
  final ValueChanged<NormalizedCropRect> onCropRectChanged;
  final double height;

  @override
  State<InteractiveCropCanvas> createState() => _InteractiveCropCanvasState();
}

class _InteractiveCropCanvasState extends State<InteractiveCropCanvas> {
  _CropDragMode _dragMode = _CropDragMode.none;
  Offset? _lastPosition;

  static const double _cornerHitRadius = 32;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.techHubColors;
    final tDims = widget.config.transformedDimensions(
      widget.imageWidth,
      widget.imageHeight,
    );
    final displayW = tDims.width > 0 ? tDims.width.toDouble() : 1.0;
    final displayH = tDims.height > 0 ? tDims.height.toDouble() : 1.0;

    return Container(
      height: widget.height,
      width: double.infinity,
      decoration: BoxDecoration(
        color: colors.surfaceVariant,
        borderRadius: AppRadii.card,
        border: Border.all(color: colors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final boxW = constraints.maxWidth;
          final boxH = constraints.maxHeight;
          const padding = 16.0;
          final availW = (boxW - padding * 2).clamp(1.0, boxW);
          final availH = (boxH - padding * 2).clamp(1.0, boxH);

          final imageRatio = displayW / displayH;
          final availRatio = availW / availH;

          final double fitW;
          final double fitH;
          if (imageRatio > availRatio) {
            fitW = availW;
            fitH = availW / imageRatio;
          } else {
            fitH = availH;
            fitW = availH * imageRatio;
          }

          final offsetX = (boxW - fitW) / 2;
          final offsetY = (boxH - fitH) / 2;
          final imageRect = Rect.fromLTWH(offsetX, offsetY, fitW, fitH);
          final crop = widget.config.cropRect;
          final pixelRect = crop.toPixelRect(
            imageWidth: tDims.width > 0 ? tDims.width : 1,
            imageHeight: tDims.height > 0 ? tDims.height : 1,
          );

          return Stack(
            children: [
              Positioned.fromRect(
                rect: imageRect,
                child: Transform.flip(
                  flipX: widget.config.flipHorizontal,
                  flipY: widget.config.flipVertical,
                  child: RotatedBox(
                    quarterTurns: widget.config.rotationTurns,
                    child: Image.file(
                      File(widget.filePath),
                      cacheWidth: 1080,
                      fit: BoxFit.fill,
                      errorBuilder: (_, _, _) => Center(
                        child: Icon(
                          Icons.broken_image_outlined,
                          size: 36,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Positioned.fromRect(
                rect: imageRect,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onPanStart: (details) =>
                      _onPanStart(details.localPosition, fitW, fitH),
                  onPanUpdate: (details) => _onPanUpdate(
                    details.localPosition,
                    fitW,
                    fitH,
                    displayW,
                    displayH,
                  ),
                  onPanEnd: (_) => _onPanEnd(),
                  onPanCancel: _onPanEnd,
                  child: CustomPaint(
                    painter: _CropOverlayPainter(
                      cropRect: crop,
                      handleColor: Colors.white,
                      accentColor: colors.primaryLight,
                    ),
                  ),
                ),
              ),
              Positioned(
                right: 10,
                bottom: 10,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.65),
                    borderRadius: AppRadii.chip,
                  ),
                  child: Text(
                    '${pixelRect.width} × ${pixelRect.height} px',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  void _onPanStart(Offset localPos, double fitW, double fitH) {
    final crop = widget.config.cropRect;
    final leftPx = crop.left * fitW;
    final topPx = crop.top * fitH;
    final rightPx = crop.right * fitW;
    final bottomPx = crop.bottom * fitH;

    final tl = Offset(leftPx, topPx);
    final tr = Offset(rightPx, topPx);
    final bl = Offset(leftPx, bottomPx);
    final br = Offset(rightPx, bottomPx);

    if ((localPos - tl).distance <= _cornerHitRadius) {
      _dragMode = _CropDragMode.topLeft;
    } else if ((localPos - tr).distance <= _cornerHitRadius) {
      _dragMode = _CropDragMode.topRight;
    } else if ((localPos - bl).distance <= _cornerHitRadius) {
      _dragMode = _CropDragMode.bottomLeft;
    } else if ((localPos - br).distance <= _cornerHitRadius) {
      _dragMode = _CropDragMode.bottomRight;
    } else if (Rect.fromLTRB(
      leftPx,
      topPx,
      rightPx,
      bottomPx,
    ).contains(localPos)) {
      _dragMode = _CropDragMode.move;
    } else {
      _dragMode = _CropDragMode.none;
    }
    _lastPosition = localPos;
  }

  void _onPanUpdate(
    Offset localPos,
    double fitW,
    double fitH,
    double displayW,
    double displayH,
  ) {
    if (_dragMode == _CropDragMode.none || _lastPosition == null) return;
    final dx = (localPos.dx - _lastPosition!.dx) / fitW;
    final dy = (localPos.dy - _lastPosition!.dy) / fitH;
    _lastPosition = localPos;

    final current = widget.config.cropRect;
    final minS = NormalizedCropRect.minSpan;

    if (_dragMode == _CropDragMode.move) {
      widget.onCropRectChanged(current.translate(dx, dy));
      return;
    }

    var l = current.left;
    var t = current.top;
    var r = current.right;
    var b = current.bottom;

    switch (_dragMode) {
      case _CropDragMode.topLeft:
        l = (l + dx).clamp(0.0, r - minS);
        t = (t + dy).clamp(0.0, b - minS);
      case _CropDragMode.topRight:
        r = (r + dx).clamp(l + minS, 1.0);
        t = (t + dy).clamp(0.0, b - minS);
      case _CropDragMode.bottomLeft:
        l = (l + dx).clamp(0.0, r - minS);
        b = (b + dy).clamp(t + minS, 1.0);
      case _CropDragMode.bottomRight:
        r = (r + dx).clamp(l + minS, 1.0);
        b = (b + dy).clamp(t + minS, 1.0);
      case _CropDragMode.move:
      case _CropDragMode.none:
        return;
    }

    final targetRatio = widget.config.resolvedAspectRatio(
      displayW.round(),
      displayH.round(),
    );
    if (targetRatio != null && targetRatio > 0) {
      // Convert pixel ratio into normalized [0..1] coordinate ratio.
      final imageRatio = displayW / displayH;
      final normRatio = targetRatio / imageRatio;

      var nextW = r - l;
      var nextH = nextW / normRatio;

      // Clamp height if exceeding available vertical space relative to anchor.
      final isTopAnchor =
          _dragMode == _CropDragMode.bottomLeft ||
          _dragMode == _CropDragMode.bottomRight;
      final isLeftAnchor =
          _dragMode == _CropDragMode.topRight ||
          _dragMode == _CropDragMode.bottomRight;

      final maxH = isTopAnchor ? (1.0 - t) : b;
      if (nextH > maxH) {
        nextH = maxH;
        nextW = nextH * normRatio;
      }
      final maxW = isLeftAnchor ? (1.0 - l) : r;
      if (nextW > maxW) {
        nextW = maxW;
        nextH = nextW / normRatio;
      }

      if (nextW >= minS && nextH >= minS) {
        if (isLeftAnchor) {
          r = l + nextW;
        } else {
          l = r - nextW;
        }
        if (isTopAnchor) {
          b = t + nextH;
        } else {
          t = b - nextH;
        }
      } else {
        return;
      }
    }

    final next = NormalizedCropRect(
      left: l.clamp(0.0, 1.0),
      top: t.clamp(0.0, 1.0),
      right: r.clamp(0.0, 1.0),
      bottom: b.clamp(0.0, 1.0),
    );
    if (next.isValid) {
      widget.onCropRectChanged(next);
    }
  }

  void _onPanEnd() {
    _dragMode = _CropDragMode.none;
    _lastPosition = null;
  }
}

class _CropOverlayPainter extends CustomPainter {
  const _CropOverlayPainter({
    required this.cropRect,
    required this.handleColor,
    required this.accentColor,
  });

  final NormalizedCropRect cropRect;
  final Color handleColor;
  final Color accentColor;

  @override
  void paint(Canvas canvas, Size size) {
    final fullRect = Offset.zero & size;
    final rect = Rect.fromLTRB(
      cropRect.left * size.width,
      cropRect.top * size.height,
      cropRect.right * size.width,
      cropRect.bottom * size.height,
    );

    // Dim area outside crop box.
    final dimPath = Path.combine(
      PathOperation.difference,
      Path()..addRect(fullRect),
      Path()..addRect(rect),
    );
    canvas.drawPath(
      dimPath,
      Paint()..color = Colors.black.withValues(alpha: 0.52),
    );

    // Subtle rule-of-thirds grid.
    final gridPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.45)
      ..strokeWidth = 1;
    final thirdW = rect.width / 3;
    final thirdH = rect.height / 3;
    canvas.drawLine(
      Offset(rect.left + thirdW, rect.top),
      Offset(rect.left + thirdW, rect.bottom),
      gridPaint,
    );
    canvas.drawLine(
      Offset(rect.left + thirdW * 2, rect.top),
      Offset(rect.left + thirdW * 2, rect.bottom),
      gridPaint,
    );
    canvas.drawLine(
      Offset(rect.left, rect.top + thirdH),
      Offset(rect.right, rect.top + thirdH),
      gridPaint,
    );
    canvas.drawLine(
      Offset(rect.left, rect.top + thirdH * 2),
      Offset(rect.right, rect.top + thirdH * 2),
      gridPaint,
    );

    // Border outline.
    canvas.drawRect(
      rect,
      Paint()
        ..color = handleColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );

    // Corner L-brackets.
    final handlePaint = Paint()
      ..color = accentColor
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    const arm = 18.0;
    final clampArmX = arm.clamp(4.0, rect.width / 2.5);
    final clampArmY = arm.clamp(4.0, rect.height / 2.5);

    // Top-left
    canvas.drawLine(
      rect.topLeft,
      rect.topLeft + Offset(clampArmX, 0),
      handlePaint,
    );
    canvas.drawLine(
      rect.topLeft,
      rect.topLeft + Offset(0, clampArmY),
      handlePaint,
    );
    // Top-right
    canvas.drawLine(
      rect.topRight,
      rect.topRight + Offset(-clampArmX, 0),
      handlePaint,
    );
    canvas.drawLine(
      rect.topRight,
      rect.topRight + Offset(0, clampArmY),
      handlePaint,
    );
    // Bottom-left
    canvas.drawLine(
      rect.bottomLeft,
      rect.bottomLeft + Offset(clampArmX, 0),
      handlePaint,
    );
    canvas.drawLine(
      rect.bottomLeft,
      rect.bottomLeft + Offset(0, -clampArmY),
      handlePaint,
    );
    // Bottom-right
    canvas.drawLine(
      rect.bottomRight,
      rect.bottomRight + Offset(-clampArmX, 0),
      handlePaint,
    );
    canvas.drawLine(
      rect.bottomRight,
      rect.bottomRight + Offset(0, -clampArmY),
      handlePaint,
    );
  }

  @override
  bool shouldRepaint(covariant _CropOverlayPainter oldDelegate) {
    return oldDelegate.cropRect != cropRect ||
        oldDelegate.accentColor != accentColor;
  }
}

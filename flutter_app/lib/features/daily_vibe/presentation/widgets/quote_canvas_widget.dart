import 'dart:io';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:techhub_app/features/daily_vibe/domain/entities/quote_design_entity.dart';

/// Shared color & font helpers for the DailyVibe Quote Canvas.
abstract final class QuoteCanvasStyleHelper {
  static Color parseHex(
    String hex, {
    Color fallback = const Color(0xFF0F172A),
  }) {
    final cleaned = hex.trim().replaceAll('#', '');
    if (cleaned.length == 6) {
      final value = int.tryParse('FF$cleaned', radix: 16);
      if (value != null) return Color(value);
    } else if (cleaned.length == 8) {
      final value = int.tryParse(cleaned, radix: 16);
      if (value != null) return Color(value);
    }
    return fallback;
  }

  static const List<({String id, String label})> fontOptions = [
    (id: 'default', label: 'Inter'),
    (id: 'lora', label: 'Lora'),
    (id: 'poppins', label: 'Poppins'),
    (id: 'playfair', label: 'Playfair'),
    (id: 'bn_sans', label: 'বাংলা Sans'),
    (id: 'bn_serif', label: 'বাংলা Serif'),
    (id: 'hi_sans', label: 'हिन्दी Sans'),
    (id: 'hi_serif', label: 'हिन्दी Serif'),
  ];

  static TextStyle resolveTextStyle({
    required String fontId,
    required double fontSize,
    required double lineHeight,
    required Color color,
    required bool hasShadow,
  }) {
    final shadows = hasShadow
        ? [
            Shadow(
              offset: const Offset(0, 2),
              blurRadius: 8,
              color: Colors.black.withValues(alpha: 0.55),
            ),
          ]
        : null;

    final base = TextStyle(
      fontSize: fontSize,
      height: lineHeight,
      color: color,
      fontWeight: FontWeight.w600,
      shadows: shadows,
    );

    return switch (fontId) {
      'lora' => GoogleFonts.lora(textStyle: base),
      'poppins' => GoogleFonts.poppins(textStyle: base),
      'playfair' => GoogleFonts.playfairDisplay(textStyle: base),
      'bn_sans' => GoogleFonts.notoSansBengali(textStyle: base),
      'bn_serif' => GoogleFonts.notoSerifBengali(textStyle: base),
      'hi_sans' => GoogleFonts.notoSansDevanagari(textStyle: base),
      'hi_serif' => GoogleFonts.notoSerifDevanagari(textStyle: base),
      _ => GoogleFonts.inter(textStyle: base),
    };
  }
}

/// Unified composition widget used for BOTH live preview and `RepaintBoundary`
/// high-resolution PNG/JPEG export so output matches preview identically.
class QuoteCanvasWidget extends StatelessWidget {
  const QuoteCanvasWidget({
    super.key,
    required this.design,
    required this.enforceWatermark,
    this.interactive = true,
    this.onTextDragDelta,
    this.onBackgroundDragDelta,
  });

  final QuoteDesign design;

  /// When `true` (non-premium user), the TechHub+ watermark is always rendered.
  final bool enforceWatermark;

  final bool interactive;
  final ValueChanged<Offset>? onTextDragDelta;
  final ValueChanged<Offset>? onBackgroundDragDelta;

  TextAlign _resolveAlign(String key) => switch (key) {
    'left' => TextAlign.left,
    'right' => TextAlign.right,
    _ => TextAlign.center,
  };

  @override
  Widget build(BuildContext context) {
    final bgColor = QuoteCanvasStyleHelper.parseHex(design.backgroundColorHex);
    final gradEnd = design.gradientEndHex != null
        ? QuoteCanvasStyleHelper.parseHex(design.gradientEndHex!)
        : bgColor;
    final textColor = QuoteCanvasStyleHelper.parseHex(
      design.textColorHex,
      fallback: Colors.white,
    );
    final showWm = enforceWatermark || design.showWatermark;
    final today = DateTime.now();
    final dateStr =
        '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';

    return AspectRatio(
      aspectRatio: design.canvasFormat.aspectRatio,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final w = constraints.maxWidth;
          final h = constraints.maxHeight;
          // Scale font cleanly relative to a 320px logical reference width.
          final scaledFontSize = (design.fontSize * (w / 320)).clamp(
            10.0,
            96.0,
          );

          final hasPhoto =
              design.backgroundMode == QuoteBackgroundMode.gallery &&
              design.localBackgroundImagePath != null &&
              design.localBackgroundImagePath!.isNotEmpty;

          return ClipRRect(
            borderRadius: BorderRadius.circular(interactive ? 16 : 0),
            child: Stack(
              fit: StackFit.expand,
              children: [
                // 1. Background layer (solid, gradient, pattern, or local photo)
                if (hasPhoto)
                  GestureDetector(
                    onPanUpdate: interactive && onBackgroundDragDelta != null
                        ? (d) => onBackgroundDragDelta!(
                            Offset(d.delta.dx / w, d.delta.dy / h),
                          )
                        : null,
                    child: Transform.translate(
                      offset: Offset(
                        design.backgroundOffsetX * w * 0.4,
                        design.backgroundOffsetY * h * 0.4,
                      ),
                      child: Transform.scale(
                        scale: design.backgroundScale,
                        child: Image.file(
                          File(design.localBackgroundImagePath!),
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => Container(color: bgColor),
                        ),
                      ),
                    ),
                  )
                else
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: design.backgroundMode == QuoteBackgroundMode.solid
                          ? bgColor
                          : null,
                      gradient:
                          design.backgroundMode != QuoteBackgroundMode.solid
                          ? LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [bgColor, gradEnd],
                            )
                          : null,
                    ),
                  ),

                // 2. Scrim overlay for photo contrast
                if (hasPhoto && design.backgroundScrimOpacity > 0)
                  ColoredBox(
                    color: Colors.black.withValues(
                      alpha: design.backgroundScrimOpacity,
                    ),
                  ),

                // 3. Procedural decorative shapes & border
                IgnorePointer(
                  child: CustomPaint(
                    painter: _QuoteDecorPainter(
                      shape: design.decorativeShape,
                      borderStyle: design.borderStyle,
                      accentColor: textColor,
                      isPatternMode:
                          design.backgroundMode == QuoteBackgroundMode.pattern,
                    ),
                  ),
                ),

                // 4. Optional date at top safe margin
                if (design.showDate)
                  Positioned(
                    top: h * 0.08,
                    left: 0,
                    right: 0,
                    child: IgnorePointer(
                      child: Text(
                        dateStr,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: textColor.withValues(alpha: 0.72),
                          fontSize: (w * 0.034).clamp(10.0, 24.0),
                          letterSpacing: 1.2,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),

                // 5. Draggable quote text + optional verified author attribution
                Align(
                  alignment: Alignment(
                    design.textOffsetX.clamp(-0.6, 0.6),
                    design.textOffsetY.clamp(-0.6, 0.6),
                  ),
                  child: GestureDetector(
                    onPanUpdate: interactive && onTextDragDelta != null
                        ? (d) => onTextDragDelta!(
                            Offset(
                              (d.delta.dx / w) * 2.0,
                              (d.delta.dy / h) * 2.0,
                            ),
                          )
                        : null,
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: w * 0.10,
                        vertical: h * 0.08,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: switch (design.textAlignKey) {
                          'left' => CrossAxisAlignment.start,
                          'right' => CrossAxisAlignment.end,
                          _ => CrossAxisAlignment.center,
                        },
                        children: [
                          Text(
                            design.text.trim().isEmpty
                                ? 'Your quote goes here'
                                : design.text.trim(),
                            textAlign: _resolveAlign(design.textAlignKey),
                            style: QuoteCanvasStyleHelper.resolveTextStyle(
                              fontId: design.fontFamily,
                              fontSize: scaledFontSize,
                              lineHeight: design.lineHeight,
                              color: textColor,
                              hasShadow: design.hasTextShadow,
                            ),
                          ),
                          if (design.showAuthor &&
                              design.hasVerifiedAuthor) ...[
                            SizedBox(height: scaledFontSize * 0.65),
                            Text(
                              '— ${design.authorName!.trim()}',
                              textAlign: _resolveAlign(design.textAlignKey),
                              style: TextStyle(
                                color: textColor.withValues(alpha: 0.8),
                                fontSize: (scaledFontSize * 0.56).clamp(
                                  10.0,
                                  28.0,
                                ),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),

                // 6. TechHub+ watermark (respects existing isPremium entitlement)
                if (showWm)
                  Positioned(
                    bottom: h * 0.045,
                    left: 0,
                    right: 0,
                    child: IgnorePointer(
                      child: Text(
                        'TechHub+ DailyVibe',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: textColor.withValues(alpha: 0.55),
                          fontSize: (w * 0.032).clamp(9.0, 20.0),
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _QuoteDecorPainter extends CustomPainter {
  const _QuoteDecorPainter({
    required this.shape,
    required this.borderStyle,
    required this.accentColor,
    required this.isPatternMode,
  });

  final QuoteDecorativeShape shape;
  final QuoteBorderStyle borderStyle;
  final Color accentColor;
  final bool isPatternMode;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    if (isPatternMode) {
      final dotPaint = Paint()..color = accentColor.withValues(alpha: 0.06);
      final step = (w / 14).clamp(16.0, 80.0);
      for (double y = step / 2; y < h; y += step) {
        for (double x = step / 2; x < w; x += step) {
          canvas.drawCircle(Offset(x, y), step * 0.06, dotPaint);
        }
      }
    }

    switch (shape) {
      case QuoteDecorativeShape.softOrbs:
        canvas.drawCircle(
          Offset(w * 0.12, h * 0.16),
          w * 0.24,
          Paint()..color = accentColor.withValues(alpha: 0.07),
        );
        canvas.drawCircle(
          Offset(w * 0.90, h * 0.84),
          w * 0.30,
          Paint()..color = accentColor.withValues(alpha: 0.06),
        );
      case QuoteDecorativeShape.cornerArcs:
        final arcPaint = Paint()
          ..color = accentColor.withValues(alpha: 0.18)
          ..style = PaintingStyle.stroke
          ..strokeWidth = (w * 0.008).clamp(1.5, 6.0);
        canvas.drawCircle(Offset(0, 0), w * 0.22, arcPaint);
        canvas.drawCircle(Offset(w, h), w * 0.28, arcPaint);
      case QuoteDecorativeShape.quotes:
        final tp = TextPainter(
          text: TextSpan(
            text: '“',
            style: TextStyle(
              color: accentColor.withValues(alpha: 0.12),
              fontSize: w * 0.26,
              fontWeight: FontWeight.w800,
              height: 0.8,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, Offset(w * 0.06, h * 0.06));
        tp.dispose();
      case QuoteDecorativeShape.none:
        break;
    }

    final inset = w * 0.045;
    final strokeW = (w * 0.005).clamp(1.2, 4.0);
    final borderPaint = Paint()
      ..color = accentColor.withValues(alpha: 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeW;

    switch (borderStyle) {
      case QuoteBorderStyle.thin:
        canvas.drawRect(
          Rect.fromLTRB(inset, inset, w - inset, h - inset),
          borderPaint,
        );
      case QuoteBorderStyle.doubleLine:
        canvas.drawRect(
          Rect.fromLTRB(inset, inset, w - inset, h - inset),
          borderPaint,
        );
        final inner = inset + strokeW * 3.5;
        canvas.drawRect(
          Rect.fromLTRB(inner, inner, w - inner, h - inner),
          borderPaint..color = accentColor.withValues(alpha: 0.2),
        );
      case QuoteBorderStyle.rounded:
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTRB(inset, inset, w - inset, h - inset),
            Radius.circular(w * 0.05),
          ),
          borderPaint,
        );
      case QuoteBorderStyle.none:
        break;
    }
  }

  @override
  bool shouldRepaint(covariant _QuoteDecorPainter oldDelegate) =>
      oldDelegate.shape != shape ||
      oldDelegate.borderStyle != borderStyle ||
      oldDelegate.accentColor != accentColor ||
      oldDelegate.isPatternMode != isPatternMode;
}

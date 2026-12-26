import 'dart:io';

import 'package:flutter/material.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/theme/app_colors.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/l10n/generated/app_localizations.dart';

/// Display mode for [VisionImageComparison].
enum VisionComparisonMode { sideBySide, slider }

/// Reusable original-vs-result image comparison widget for AI Vision Studio.
///
/// Supports responsive side-by-side comparison, interactive before/after slider,
/// optional pinch-to-zoom, localized labels, accessible semantics, and
/// reduced-motion respect.
class VisionImageComparison extends StatefulWidget {
  const VisionImageComparison({
    super.key,
    required this.originalPath,
    required this.resultPath,
    this.initialMode = VisionComparisonMode.slider,
    this.enableZoom = true,
    this.height = 280,
    this.originalLabel,
    this.resultLabel,
  });

  final String originalPath;
  final String resultPath;
  final VisionComparisonMode initialMode;
  final bool enableZoom;
  final double height;
  final String? originalLabel;
  final String? resultLabel;

  @override
  State<VisionImageComparison> createState() => _VisionImageComparisonState();
}

class _VisionImageComparisonState extends State<VisionImageComparison> {
  late VisionComparisonMode _mode;
  double _split = 0.5;

  @override
  void initState() {
    super.initState();
    _mode = widget.initialMode;
  }

  Widget _buildImage(String path, String semanticLabel, {BoxFit fit = BoxFit.cover}) {
    final image = Image.file(
      File(path),
      fit: fit,
      width: double.infinity,
      height: double.infinity,
      semanticLabel: semanticLabel,
      errorBuilder: (context, _, _) => Container(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        alignment: Alignment.center,
        child: Icon(
          Icons.broken_image_outlined,
          color: context.techHubColors.textSecondary,
        ),
      ),
    );
    if (!widget.enableZoom) return image;
    return InteractiveViewer(
      minScale: 1,
      maxScale: 4,
      child: image,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = context.techHubColors;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final origLabel = widget.originalLabel ?? l10n.visionOriginalLabel;
    final resLabel = widget.resultLabel ?? l10n.visionResultLabel;

    return TechHubCard(
      padding: const EdgeInsets.all(AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            children: [
              SegmentedButton<VisionComparisonMode>(
                showSelectedIcon: false,
                segments: [
                  ButtonSegment(
                    value: VisionComparisonMode.slider,
                    icon: const Icon(Icons.compare_rounded, size: 18),
                    label: Text(l10n.visionBeforeAfterSlider),
                  ),
                  ButtonSegment(
                    value: VisionComparisonMode.sideBySide,
                    icon: const Icon(Icons.view_column_outlined, size: 18),
                    label: Text(l10n.visionSideBySide),
                  ),
                ],
                selected: {_mode},
                onSelectionChanged: (selection) {
                  setState(() => _mode = selection.first);
                },
              ),
              if (widget.enableZoom)
                Text(
                  l10n.visionZoomHint,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          AnimatedSwitcher(
            duration: disableAnimations
                ? Duration.zero
                : const Duration(milliseconds: 200),
            child: _mode == VisionComparisonMode.sideBySide
                ? _SideBySideView(
                    key: const ValueKey('side_by_side'),
                    originalLabel: origLabel,
                    resultLabel: resLabel,
                    originalChild: _buildImage(widget.originalPath, origLabel),
                    resultChild: _buildImage(widget.resultPath, resLabel),
                    height: widget.height,
                  )
                : _SliderComparisonView(
                    key: const ValueKey('slider'),
                    split: _split,
                    onSplitChanged: (value) => setState(() => _split = value),
                    originalLabel: origLabel,
                    resultLabel: resLabel,
                    sliderSemanticLabel: l10n.visionComparisonSliderLabel,
                    originalChild: _buildImage(widget.originalPath, origLabel),
                    resultChild: _buildImage(widget.resultPath, resLabel),
                    height: widget.height,
                  ),
          ),
        ],
      ),
    );
  }
}

class _SideBySideView extends StatelessWidget {
  const _SideBySideView({
    super.key,
    required this.originalLabel,
    required this.resultLabel,
    required this.originalChild,
    required this.resultChild,
    required this.height,
  });

  final String originalLabel;
  final String resultLabel;
  final Widget originalChild;
  final Widget resultChild;
  final double height;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final stackVertically = constraints.maxWidth < 380;
        final tileHeight = stackVertically ? height * 0.7 : height;

        final origTile = _LabeledFrame(
          label: originalLabel,
          height: tileHeight,
          child: originalChild,
        );
        final resTile = _LabeledFrame(
          label: resultLabel,
          height: tileHeight,
          child: resultChild,
        );

        if (stackVertically) {
          return Column(
            children: [
              origTile,
              const SizedBox(height: AppSpacing.xs),
              resTile,
            ],
          );
        }
        return Row(
          children: [
            Expanded(child: origTile),
            const SizedBox(width: AppSpacing.xs),
            Expanded(child: resTile),
          ],
        );
      },
    );
  }
}

class _SliderComparisonView extends StatelessWidget {
  const _SliderComparisonView({
    super.key,
    required this.split,
    required this.onSplitChanged,
    required this.originalLabel,
    required this.resultLabel,
    required this.sliderSemanticLabel,
    required this.originalChild,
    required this.resultChild,
    required this.height,
  });

  final double split;
  final ValueChanged<double> onSplitChanged;
  final String originalLabel;
  final String resultLabel;
  final String sliderSemanticLabel;
  final Widget originalChild;
  final Widget resultChild;
  final double height;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final dividerX = (width * split).clamp(0.0, width);

        return Semantics(
          label: sliderSemanticLabel,
          slider: true,
          value: '${(split * 100).round()}%',
          increasedValue: '${((split + 0.1).clamp(0.05, 0.95) * 100).round()}%',
          decreasedValue: '${((split - 0.1).clamp(0.05, 0.95) * 100).round()}%',
          onIncrease: () => onSplitChanged((split + 0.1).clamp(0.05, 0.95)),
          onDecrease: () => onSplitChanged((split - 0.1).clamp(0.05, 0.95)),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onHorizontalDragUpdate: (details) {
              if (width <= 0) return;
              final next = (details.localPosition.dx / width).clamp(0.05, 0.95);
              onSplitChanged(next);
            },
            onTapDown: (details) {
              if (width <= 0) return;
              final next = (details.localPosition.dx / width).clamp(0.05, 0.95);
              onSplitChanged(next);
            },
            child: ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: SizedBox(
                height: height,
                width: double.infinity,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    // Result (right / base)
                    resultChild,
                    // Original (left / clipped)
                    ClipRect(
                      clipper: _LeftClipper(dividerX),
                      child: originalChild,
                    ),
                    // Divider line + handle
                    Positioned(
                      left: dividerX - 1.5,
                      top: 0,
                      bottom: 0,
                      child: Container(
                        width: 3,
                        color: Colors.white.withValues(alpha: 0.92),
                      ),
                    ),
                    Positioned(
                      left: (dividerX - 20).clamp(0.0, width - 40),
                      top: (height / 2) - 20,
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Theme.of(context).colorScheme.primary,
                          border: Border.all(color: Colors.white, width: 2),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.28),
                              blurRadius: 8,
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.drag_indicator_rounded,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                    ),
                    Positioned(
                      left: AppSpacing.xs,
                      top: AppSpacing.xs,
                      child: _OverlayPill(label: originalLabel),
                    ),
                    Positioned(
                      right: AppSpacing.xs,
                      top: AppSpacing.xs,
                      child: _OverlayPill(label: resultLabel),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _LeftClipper extends CustomClipper<Rect> {
  const _LeftClipper(this.width);

  final double width;

  @override
  Rect getClip(Size size) => Rect.fromLTWH(0, 0, width, size.height);

  @override
  bool shouldReclip(covariant _LeftClipper oldClipper) =>
      oldClipper.width != width;
}

class _LabeledFrame extends StatelessWidget {
  const _LabeledFrame({
    required this.label,
    required this.height,
    required this.child,
  });

  final String label;
  final double height;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: SizedBox(
        height: height,
        child: Stack(
          fit: StackFit.expand,
          children: [
            child,
            Positioned(
              left: AppSpacing.xs,
              top: AppSpacing.xs,
              child: _OverlayPill(label: label),
            ),
          ],
        ),
      ),
    );
  }
}

class _OverlayPill extends StatelessWidget {
  const _OverlayPill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xs,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.62),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: Colors.white,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

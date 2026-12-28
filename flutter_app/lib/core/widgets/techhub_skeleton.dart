import 'package:flutter/material.dart';
import 'package:techhub_app/core/constants/app_durations.dart';
import 'package:techhub_app/core/constants/app_radii.dart';
import 'package:techhub_app/core/theme/app_colors.dart';

/// Zero-dependency loading placeholder respecting reduced-motion settings.
class TechHubSkeleton extends StatefulWidget {
  const TechHubSkeleton({
    super.key,
    this.height = 16,
    this.width = double.infinity,
    this.borderRadius = AppRadii.card,
  });

  final double height;
  final double width;
  final BorderRadius borderRadius;

  @override
  State<TechHubSkeleton> createState() => _TechHubSkeletonState();
}

class _TechHubSkeletonState extends State<TechHubSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (AppDurations.resolve(context, AppDurations.slow) == Duration.zero) {
      _controller.stop();
      _controller.value = 0.5;
    } else if (!_controller.isAnimating) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final base = context.techHubColors.surfaceVariant;
    return AnimatedBuilder(
      animation: _controller,
      builder: (_, _) => Container(
        width: widget.width,
        height: widget.height,
        decoration: BoxDecoration(
          color: base.withValues(alpha: 0.55 + (_controller.value * 0.35)),
          borderRadius: widget.borderRadius,
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:techhub_app/core/constants/app_durations.dart';
import 'package:techhub_app/core/constants/app_radii.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/theme/app_colors.dart';

/// Standard TechHub+ surface card with consistent border, radius, and optional tap feedback.
class TechHubCard extends StatelessWidget {
  const TechHubCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.cardPadding),
    this.onTap,
    this.backgroundColor,
    this.borderColor,
    this.semanticLabel,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Color? backgroundColor;
  final Color? borderColor;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.techHubColors;
    final resolvedBg = backgroundColor ?? Theme.of(context).colorScheme.surface;
    final resolvedBorder = borderColor ?? colors.border;

    final content = AnimatedContainer(
      duration: AppDurations.resolve(context, AppDurations.normal),
      curve: Curves.easeOutCubic,
      decoration: BoxDecoration(
        color: resolvedBg,
        borderRadius: AppRadii.card,
        border: Border.all(color: resolvedBorder),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: AppRadii.card,
        clipBehavior: Clip.antiAlias,
        child: onTap != null
            ? InkWell(
                onTap: onTap,
                borderRadius: AppRadii.card,
                child: Padding(padding: padding, child: child),
              )
            : Padding(padding: padding, child: child),
      ),
    );

    if (semanticLabel != null) {
      return Semantics(
        container: true,
        button: onTap != null,
        label: semanticLabel,
        child: content,
      );
    }
    return content;
  }
}

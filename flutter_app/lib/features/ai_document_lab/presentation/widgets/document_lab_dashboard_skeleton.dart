import 'package:flutter/material.dart';
import 'package:techhub_app/core/constants/app_durations.dart';
import 'package:techhub_app/core/constants/app_radii.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/theme/app_colors.dart';

/// Subtle, reduced-motion-safe skeleton displayed during initial catalog loading.
class DocumentLabDashboardSkeleton extends StatelessWidget {
  const DocumentLabDashboardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.techHubColors;
    final disableMotion = MediaQuery.disableAnimationsOf(context);
    final baseColor = colors.surfaceVariant;

    Widget block({double height = 16, double? width, BorderRadius? radius}) {
      return AnimatedOpacity(
        duration: AppDurations.resolve(context, AppDurations.normal),
        opacity: disableMotion ? 0.85 : 0.72,
        child: Container(
          height: height,
          width: width,
          decoration: BoxDecoration(
            color: baseColor,
            borderRadius: radius ?? AppRadii.button,
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        block(height: 156, radius: AppRadii.card),
        const SizedBox(height: AppSpacing.lg),
        block(height: 20, width: 120),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: [
            Expanded(child: block(height: 112, radius: AppRadii.card)),
            const SizedBox(width: AppSpacing.sm),
            Expanded(child: block(height: 112, radius: AppRadii.card)),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: [
            Expanded(child: block(height: 112, radius: AppRadii.card)),
            const SizedBox(width: AppSpacing.sm),
            Expanded(child: block(height: 112, radius: AppRadii.card)),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        block(height: 20, width: 140),
        const SizedBox(height: AppSpacing.sm),
        block(height: 88, radius: AppRadii.card),
        const SizedBox(height: AppSpacing.sm),
        block(height: 88, radius: AppRadii.card),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import 'package:techhub_app/core/constants/app_radii.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/widgets/techhub_skeleton.dart';

/// Reduced-motion-safe skeleton displayed during initial Document Lab catalog loading.
class DocumentLabDashboardSkeleton extends StatelessWidget {
  const DocumentLabDashboardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TechHubSkeleton(height: 164, borderRadius: AppRadii.hero),
        SizedBox(height: AppSpacing.lg),
        Align(
          alignment: Alignment.centerLeft,
          child: TechHubSkeleton(
            height: 20,
            width: 140,
            borderRadius: AppRadii.button,
          ),
        ),
        SizedBox(height: AppSpacing.sm),
        Row(
          children: [
            Expanded(
              child: TechHubSkeleton(height: 120, borderRadius: AppRadii.card),
            ),
            SizedBox(width: AppSpacing.sm),
            Expanded(
              child: TechHubSkeleton(height: 120, borderRadius: AppRadii.card),
            ),
          ],
        ),
        SizedBox(height: AppSpacing.sm),
        Row(
          children: [
            Expanded(
              child: TechHubSkeleton(height: 120, borderRadius: AppRadii.card),
            ),
            SizedBox(width: AppSpacing.sm),
            Expanded(
              child: TechHubSkeleton(height: 120, borderRadius: AppRadii.card),
            ),
          ],
        ),
        SizedBox(height: AppSpacing.lg),
        Align(
          alignment: Alignment.centerLeft,
          child: TechHubSkeleton(
            height: 20,
            width: 160,
            borderRadius: AppRadii.button,
          ),
        ),
        SizedBox(height: AppSpacing.sm),
        TechHubSkeleton(height: 92, borderRadius: AppRadii.card),
        SizedBox(height: AppSpacing.sm),
        TechHubSkeleton(height: 92, borderRadius: AppRadii.card),
      ],
    );
  }
}

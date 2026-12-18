import 'package:flutter/material.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';

/// Standard TechHub+ loading indicator with optional accessible status label.
class TechHubLoadingIndicator extends StatelessWidget {
  const TechHubLoadingIndicator({
    super.key,
    this.label,
    this.size = 28,
  });

  final String? label;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: label ?? 'Loading',
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: size,
              height: size,
              child: CircularProgressIndicator(
                strokeWidth: 2.8,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
            if (label != null) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(
                label!,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

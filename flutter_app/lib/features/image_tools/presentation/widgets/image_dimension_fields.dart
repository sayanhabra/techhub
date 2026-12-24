import 'package:flutter/material.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/theme/app_colors.dart';
import 'package:techhub_app/core/widgets/widgets.dart';

/// Reusable width × height input fields with aspect-ratio lock toggle.
///
/// Numeric validation is delegated to callers via `ImageDimensionUtils`.
class ImageDimensionFields extends StatelessWidget {
  const ImageDimensionFields({
    super.key,
    required this.widthController,
    required this.heightController,
    required this.maintainAspectRatio,
    required this.onMaintainAspectRatioChanged,
    this.onWidthChanged,
    this.onHeightChanged,
    this.widthError,
    this.heightError,
    this.helperText,
    this.isLocked = false,
  });

  final TextEditingController widthController;
  final TextEditingController heightController;
  final bool maintainAspectRatio;
  final ValueChanged<bool> onMaintainAspectRatioChanged;
  final ValueChanged<String>? onWidthChanged;
  final ValueChanged<String>? onHeightChanged;
  final String? widthError;
  final String? heightError;
  final String? helperText;
  final bool isLocked;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.techHubColors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: TechHubTextField(
                controller: widthController,
                label: 'Width (px)',
                hintText: 'e.g. 1920',
                errorText: widthError,
                enabled: !isLocked,
                keyboardType: TextInputType.number,
                onChanged: onWidthChanged,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: TechHubTextField(
                controller: heightController,
                label: 'Height (px)',
                hintText: 'e.g. 1080',
                errorText: heightError,
                enabled: !isLocked,
                keyboardType: TextInputType.number,
                onChanged: onHeightChanged,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        SwitchListTile.adaptive(
          contentPadding: EdgeInsets.zero,
          value: maintainAspectRatio,
          title: Text(
            'Maintain aspect ratio',
            style: theme.textTheme.bodyMedium,
          ),
          onChanged: isLocked ? null : onMaintainAspectRatioChanged,
        ),
        if (helperText != null && helperText!.isNotEmpty)
          Text(
            helperText!,
            style: theme.textTheme.bodySmall?.copyWith(
              color: colors.textSecondary,
            ),
          ),
      ],
    );
  }
}

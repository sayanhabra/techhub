import 'package:flutter/material.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/techhub_icons/app_icons.dart';

/// Reusable empty state for image tool workspaces backed by [TechHubEmptyState].
class ImageEmptyState extends StatelessWidget {
  const ImageEmptyState({
    super.key,
    required this.title,
    required this.subtitle,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return TechHubCard(
      child: TechHubEmptyState(
        title: title,
        subtitle: subtitle,
        svgIcon: AppIcons.images,
        actionLabel: actionLabel,
        actionSvgIcon: AppIcons.add,
        onAction: onAction,
      ),
    );
  }
}

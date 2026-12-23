import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/routing/app_routes.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/l10n/generated/app_localizations.dart';
import 'package:techhub_app/techhub_icons/app_icons.dart';

/// Fallback screen displayed for unknown or malformed routes.
class NotFoundScreen extends StatelessWidget {
  const NotFoundScreen({super.key, this.location});

  final String? location;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.pageNotFoundTitle)),
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.screenHorizontal),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TechHubEmptyState(
                  icon: Icons.wrong_location_outlined,
                  svgIcon: AppIcons.error,
                  illustration: AppIllustrations.featureProductivity,
                  title: l10n.pageNotFoundTitle,
                  subtitle: location != null
                      ? '${l10n.pageNotFoundSubtitle} ($location)'
                      : l10n.pageNotFoundSubtitle,
                ),
                TechHubPrimaryButton(
                  label: l10n.backToHome,
                  icon: Icons.home_outlined,
                  svgIcon: AppIcons.home,
                  onPressed: () => context.go(AppRoutes.home),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

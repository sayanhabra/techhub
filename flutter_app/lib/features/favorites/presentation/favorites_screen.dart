import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/routing/app_routes.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/l10n/generated/app_localizations.dart';

/// Favorites placeholder screen for Phase 6 (persistent local cache and
/// authenticated `/api/v1/sync/favorites` integration arrive in Phase 8).
class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.favorites)),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.screenHorizontal),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: TechHubCard(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TechHubEmptyState(
                      icon: Icons.favorite_outline_rounded,
                      title: l10n.favoritesEmptyTitle,
                      subtitle: l10n.favoritesSyncDeferredNotice,
                    ),
                    TechHubPrimaryButton(
                      label: l10n.browseTools,
                      icon: Icons.explore_outlined,
                      onPressed: () => context.go(AppRoutes.explore),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

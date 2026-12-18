import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:techhub_app/core/routing/app_routes.dart';
import 'package:techhub_app/core/widgets/techhub_bottom_nav_shell.dart';
import 'package:techhub_app/features/catalog/presentation/tool_detail_placeholder_screen.dart';
import 'package:techhub_app/features/design_preview/design_system_preview_screen.dart';
import 'package:techhub_app/features/explore/presentation/explore_screen.dart';
import 'package:techhub_app/features/favorites/presentation/favorites_screen.dart';
import 'package:techhub_app/features/home/presentation/home_screen.dart';
import 'package:techhub_app/features/profile/presentation/profile_screen.dart';
import 'package:techhub_app/features/profile/presentation/profile_subpages.dart';
import 'package:techhub_app/features/routing/not_found_screen.dart';

/// Overridable initial route path (used for deep-link tests).
final initialLocationProvider = Provider<String>((ref) => AppRoutes.home);

/// Keeps a single [GoRouter] instance alive across theme and locale rebuilds.
final appRouterProvider = Provider<GoRouter>((ref) {
  final initialLocation = ref.watch(initialLocationProvider);
  final router = createAppRouter(initialLocation: initialLocation);
  ref.onDispose(router.dispose);
  return router;
});

/// Centralized declarative router for TechHub+.
GoRouter createAppRouter({
  String initialLocation = AppRoutes.home,
  GlobalKey<NavigatorState>? rootNavigatorKey,
}) {
  final rootKey = rootNavigatorKey ?? GlobalKey<NavigatorState>(debugLabel: 'root');

  return GoRouter(
    navigatorKey: rootKey,
    initialLocation: initialLocation,
    routes: [
      GoRoute(
        path: AppRoutes.root,
        redirect: (_, _) => AppRoutes.home,
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return TechHubBottomNavShell(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.home,
                name: 'home',
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.explore,
                name: 'explore',
                builder: (context, state) => ExploreScreen(
                  initialCategoryParam: state.uri.queryParameters['category'],
                  autofocusSearch: state.uri.queryParameters['focus'] == '1',
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.favorites,
                name: 'favorites',
                builder: (context, state) => const FavoritesScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.profile,
                name: 'profile',
                builder: (context, state) => const ProfileScreen(),
                routes: [
                  GoRoute(
                    path: AppRoutes.settingsSegment,
                    name: 'appSettings',
                    parentNavigatorKey: rootKey,
                    builder: (context, state) => const AppSettingsScreen(),
                  ),
                  GoRoute(
                    path: AppRoutes.privacySegment,
                    name: 'privacyPolicy',
                    parentNavigatorKey: rootKey,
                    builder: (context, state) => const LegalInfoScreen(
                      type: LegalDocumentType.privacy,
                    ),
                  ),
                  GoRoute(
                    path: AppRoutes.termsSegment,
                    name: 'termsAndConditions',
                    parentNavigatorKey: rootKey,
                    builder: (context, state) => const LegalInfoScreen(
                      type: LegalDocumentType.terms,
                    ),
                  ),
                  GoRoute(
                    path: AppRoutes.aboutSegment,
                    name: 'aboutTechHub',
                    parentNavigatorKey: rootKey,
                    builder: (context, state) => const AboutScreen(),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.toolDetailPattern,
        name: 'toolDetail',
        parentNavigatorKey: rootKey,
        builder: (context, state) => ToolDetailPlaceholderScreen(
          slug: state.pathParameters['slug'] ?? '',
          heroTag: state.extra as String?,
        ),
      ),
      GoRoute(
        path: AppRoutes.designSystem,
        name: 'designSystem',
        parentNavigatorKey: rootKey,
        builder: (context, state) => const DesignSystemPreviewScreen(),
      ),
    ],
    errorBuilder: (context, state) => NotFoundScreen(
      location: state.uri.toString(),
    ),
  );
}

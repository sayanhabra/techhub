import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:techhub_app/core/routing/app_routes.dart';
import 'package:techhub_app/core/widgets/techhub_bottom_nav_shell.dart';
import 'package:techhub_app/features/ai_productivity_lab/domain/productivity.dart';
import 'package:techhub_app/features/ai_productivity_lab/presentation/dashboard.dart';
import 'package:techhub_app/features/ai_productivity_lab/presentation/workspace.dart';
import 'package:techhub_app/features/ai_vision_studio/presentation/screens/vision_history_screen.dart';
import 'package:techhub_app/features/ai_vision_studio/presentation/screens/vision_studio_dashboard_screen.dart';
import 'package:techhub_app/features/ai_writing_lab/presentation/screens/writing_dashboard_screen.dart';
import 'package:techhub_app/features/ai_writing_lab/presentation/screens/writing_history_screen.dart';
import 'package:techhub_app/features/ai_document_lab/presentation/screens/ai_chat_pdf_screen.dart';
import 'package:techhub_app/features/ai_document_lab/presentation/screens/ai_assignment_helper_screen.dart';
import 'package:techhub_app/features/ai_document_lab/presentation/screens/ai_cover_letter_screen.dart';
import 'package:techhub_app/features/ai_document_lab/presentation/screens/ai_document_lab_dashboard_screen.dart';
import 'package:techhub_app/features/ai_document_lab/presentation/screens/ai_document_simplifier_screen.dart';
import 'package:techhub_app/features/ai_document_lab/presentation/screens/ai_document_translator_screen.dart';
import 'package:techhub_app/features/ai_document_lab/presentation/screens/ai_flashcards_screen.dart';
import 'package:techhub_app/features/ai_document_lab/presentation/screens/ai_invoice_generator_screen.dart';
import 'package:techhub_app/features/ai_document_lab/presentation/screens/ai_job_matcher_screen.dart';
import 'package:techhub_app/features/ai_document_lab/presentation/screens/ai_key_points_screen.dart';
import 'package:techhub_app/features/ai_document_lab/presentation/screens/ai_meeting_summary_screen.dart';
import 'package:techhub_app/features/ai_document_lab/presentation/screens/ai_notes_to_quiz_screen.dart';
import 'package:techhub_app/features/ai_document_lab/presentation/screens/ai_pdf_summary_screen.dart';
import 'package:techhub_app/features/ai_document_lab/presentation/screens/ai_resume_analyzer_screen.dart';
import 'package:techhub_app/features/ai_document_lab/presentation/screens/ai_resume_builder_screen.dart';
import 'package:techhub_app/features/ai_document_lab/presentation/screens/ai_study_notes_screen.dart';
import 'package:techhub_app/features/auth/domain/auth_state.dart';
import 'package:techhub_app/features/auth/presentation/controllers/auth_controller.dart';
import 'package:techhub_app/features/auth/presentation/screens/account_screen.dart';
import 'package:techhub_app/features/auth/presentation/screens/auth_gate_screen.dart';
import 'package:techhub_app/features/auth/presentation/screens/login_screen.dart';
import 'package:techhub_app/features/auth/presentation/screens/register_screen.dart';
import 'package:techhub_app/features/catalog/presentation/screens/category_details_screen.dart';
import 'package:techhub_app/features/catalog/presentation/screens/tool_detail_screen.dart';
import 'package:techhub_app/features/daily_vibe/domain/entities/quote_entity.dart';
import 'package:techhub_app/features/daily_vibe/presentation/screens/daily_vibe_ai_generator_screen.dart';
import 'package:techhub_app/features/daily_vibe/presentation/screens/daily_vibe_favorites_screen.dart';
import 'package:techhub_app/features/daily_vibe/presentation/screens/daily_vibe_home_screen.dart';
import 'package:techhub_app/features/daily_vibe/presentation/screens/daily_vibe_quote_detail_screen.dart';
import 'package:techhub_app/features/daily_vibe/presentation/screens/daily_vibe_settings_screen.dart';
import 'package:techhub_app/features/daily_vibe/presentation/screens/daily_vibe_template_gallery_screen.dart';
import 'package:techhub_app/features/daily_vibe/presentation/screens/quote_designer_screen.dart';
import 'package:techhub_app/features/design_preview/design_system_preview_screen.dart';
import 'package:techhub_app/features/explore/presentation/explore_screen.dart';
import 'package:techhub_app/features/favorites/presentation/favorites_screen.dart';
import 'package:techhub_app/features/guides/domain/entities/guide_entity.dart';
import 'package:techhub_app/features/guides/presentation/screens/guide_detail_screen.dart';
import 'package:techhub_app/features/guides/presentation/screens/guides_screen.dart';
import 'package:techhub_app/features/history/presentation/screens/execution_history_screen.dart';
import 'package:techhub_app/features/home/presentation/home_screen.dart';
import 'package:techhub_app/features/profile/presentation/profile_screen.dart';
import 'package:techhub_app/features/profile/presentation/profile_subpages.dart';
import 'package:techhub_app/features/qr_barcode/presentation/screens/qr_barcode_history_screen.dart';
import 'package:techhub_app/features/routing/not_found_screen.dart';

/// Overridable initial route path (used for deep-link tests).
final initialLocationProvider = Provider<String>((ref) => AppRoutes.home);

/// Keeps a single [GoRouter] instance alive across theme, locale, and auth rebuilds.
final appRouterProvider = Provider<GoRouter>((ref) {
  final initialLocation = ref.watch(initialLocationProvider);
  final refreshNotifier = ValueNotifier<int>(0);
  ref.onDispose(refreshNotifier.dispose);

  ref.listen<AuthState>(authControllerProvider, (_, _) {
    refreshNotifier.value++;
  });

  final router = createAppRouter(
    initialLocation: initialLocation,
    readAuthState: () => ref.read(authControllerProvider),
    refreshListenable: refreshNotifier,
  );
  ref.onDispose(router.dispose);
  return router;
});

bool _isProtectedPath(String path) => path == AppRoutes.accountDetails;

bool _isAuthPath(String path) =>
    path == AppRoutes.login || path == AppRoutes.register;

/// Validates optional `redirect` query params to prevent open redirects or loops.
String? sanitizeRedirectTarget(String? raw) {
  if (raw == null || raw.isEmpty) return null;
  if (!raw.startsWith('/') || raw.startsWith('//')) return null;
  final parsed = Uri.tryParse(raw);
  if (parsed == null || _isAuthPath(parsed.path)) return null;
  return raw;
}

/// Centralized declarative router for TechHub+ with auth & guest protection.
GoRouter createAppRouter({
  String initialLocation = AppRoutes.home,
  GlobalKey<NavigatorState>? rootNavigatorKey,
  AuthState Function()? readAuthState,
  Listenable? refreshListenable,
}) {
  final rootKey =
      rootNavigatorKey ?? GlobalKey<NavigatorState>(debugLabel: 'root');

  return GoRouter(
    navigatorKey: rootKey,
    initialLocation: initialLocation,
    refreshListenable: refreshListenable,
    redirect: (context, state) {
      if (readAuthState == null) return null;
      final authState = readAuthState();
      final path = state.uri.path;

      if (authState.isInitializing) {
        return null;
      }

      if (authState.isAuthenticated) {
        if (_isAuthPath(path)) {
          final target = sanitizeRedirectTarget(
            state.uri.queryParameters['redirect'],
          );
          return target ?? AppRoutes.home;
        }
        return null;
      }

      if (_isProtectedPath(path)) {
        if (authState.justSignedOut) {
          return AppRoutes.home;
        }
        return Uri(
          path: AppRoutes.login,
          queryParameters: {'redirect': state.uri.toString()},
        ).toString();
      }

      return null;
    },
    routes: [
      GoRoute(path: AppRoutes.root, redirect: (_, _) => AppRoutes.home),
      GoRoute(
        path: AppRoutes.login,
        name: 'login',
        parentNavigatorKey: rootKey,
        builder: (context, state) => LoginScreen(
          redirectTo: sanitizeRedirectTarget(
            state.uri.queryParameters['redirect'],
          ),
        ),
      ),
      GoRoute(
        path: AppRoutes.register,
        name: 'register',
        parentNavigatorKey: rootKey,
        builder: (context, state) => RegisterScreen(
          redirectTo: sanitizeRedirectTarget(
            state.uri.queryParameters['redirect'],
          ),
        ),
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
                    path: AppRoutes.accountSegment,
                    name: 'accountDetails',
                    parentNavigatorKey: rootKey,
                    builder: (context, state) =>
                        const AuthGateScreen(child: AccountScreen()),
                  ),
                  GoRoute(
                    path: AppRoutes.settingsSegment,
                    name: 'appSettings',
                    parentNavigatorKey: rootKey,
                    builder: (context, state) => const AppSettingsScreen(),
                  ),
                  GoRoute(
                    path: AppRoutes.historySegment,
                    name: 'executionHistory',
                    parentNavigatorKey: rootKey,
                    builder: (context, state) => const ExecutionHistoryScreen(),
                  ),
                  GoRoute(
                    path: AppRoutes.privacySegment,
                    name: 'privacyPolicy',
                    parentNavigatorKey: rootKey,
                    builder: (context, state) =>
                        const LegalInfoScreen(type: LegalDocumentType.privacy),
                  ),
                  GoRoute(
                    path: AppRoutes.termsSegment,
                    name: 'termsAndConditions',
                    parentNavigatorKey: rootKey,
                    builder: (context, state) =>
                        const LegalInfoScreen(type: LegalDocumentType.terms),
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
        path: AppRoutes.categoryDetailPattern,
        name: 'categoryDetail',
        parentNavigatorKey: rootKey,
        builder: (context, state) => CategoryDetailsScreen(
          slug: state.pathParameters['slug'] ?? '',
        ),
      ),
      GoRoute(
        path: AppRoutes.toolDetailPattern,
        name: 'toolDetail',
        parentNavigatorKey: rootKey,
        builder: (context, state) => ToolDetailScreen(
          slug: state.pathParameters['slug'] ?? '',
          heroTag: state.extra as String?,
        ),
      ),
      GoRoute(
        path: AppRoutes.qrHistory,
        name: 'qrHistory',
        parentNavigatorKey: rootKey,
        builder: (context, state) => const QrBarcodeHistoryScreen(),
      ),
      GoRoute(
        path: AppRoutes.dailyVibe,
        name: 'dailyVibe',
        parentNavigatorKey: rootKey,
        builder: (context, state) => const DailyVibeHomeScreen(),
      ),
      GoRoute(
        path: AppRoutes.dailyVibeFavorites,
        name: 'dailyVibeFavorites',
        parentNavigatorKey: rootKey,
        builder: (context, state) => const DailyVibeFavoritesScreen(),
      ),
      GoRoute(
        path: AppRoutes.dailyVibeDesigner,
        name: 'dailyVibeDesigner',
        parentNavigatorKey: rootKey,
        builder: (context, state) => QuoteDesignerScreen(
          initialQuote: state.extra is Quote ? state.extra as Quote : null,
        ),
      ),
      GoRoute(
        path: AppRoutes.dailyVibeSettings,
        name: 'dailyVibeSettings',
        parentNavigatorKey: rootKey,
        builder: (context, state) => const DailyVibeSettingsScreen(),
      ),
      GoRoute(
        path: AppRoutes.dailyVibeAi,
        name: 'dailyVibeAi',
        parentNavigatorKey: rootKey,
        builder: (context, state) => const DailyVibeAiGeneratorScreen(),
      ),
      GoRoute(
        path: AppRoutes.dailyVibeTemplates,
        name: 'dailyVibeTemplates',
        parentNavigatorKey: rootKey,
        builder: (context, state) => const DailyVibeTemplateGalleryScreen(),
      ),
      GoRoute(
        path: AppRoutes.dailyVibeQuoteDetailPattern,
        name: 'dailyVibeQuoteDetail',
        parentNavigatorKey: rootKey,
        builder: (context, state) => DailyVibeQuoteDetailScreen(
          quoteId: state.pathParameters['id'] ?? '',
          initialQuote: state.extra is Quote ? state.extra as Quote : null,
        ),
      ),
      GoRoute(
        path: AppRoutes.aiWritingHistory,
        name: 'aiWritingHistory',
        parentNavigatorKey: rootKey,
        builder: (context, state) => const WritingHistoryScreen(),
      ),
      GoRoute(
        path: AppRoutes.aiWritingLab,
        name: 'aiWritingLab',
        parentNavigatorKey: rootKey,
        builder: (context, state) => const WritingDashboardScreen(),
      ),
      GoRoute(
        path: AppRoutes.aiProductivityLab,
        name: 'aiProductivityLab',
        parentNavigatorKey: rootKey,
        builder: (context, state) => const ProductivityDashboard(),
      ),
      GoRoute(
        path: AppRoutes.aiProductivityTool,
        name: 'aiProductivityTool',
        parentNavigatorKey: rootKey,
        redirect: (context, state) => ProductivityTool.byId.containsKey(state.pathParameters['tool'])
            ? null
            : AppRoutes.aiProductivityLab,
        builder: (context, state) => ProductivityWorkspace(
          tool: ProductivityTool.byId[state.pathParameters['tool']]!,
        ),
      ),
      GoRoute(
        path: AppRoutes.aiVisionStudio,
        name: 'aiVisionStudio',
        parentNavigatorKey: rootKey,
        builder: (context, state) => const VisionStudioDashboardScreen(),
      ),
      GoRoute(
        path: AppRoutes.aiVisionHistory,
        name: 'aiVisionHistory',
        parentNavigatorKey: rootKey,
        builder: (context, state) => const VisionHistoryScreen(),
      ),
      GoRoute(
        path: AppRoutes.aiVisionFavorites,
        name: 'aiVisionFavorites',
        parentNavigatorKey: rootKey,
        builder: (context, state) =>
            const VisionHistoryScreen(initialFavoritesOnly: true),
      ),
      GoRoute(
        path: AppRoutes.aiDocumentLab,
        name: 'aiDocumentLab',
        parentNavigatorKey: rootKey,
        builder: (context, state) => const AiDocumentLabDashboardScreen(),
      ),
      GoRoute(
        path: AppRoutes.aiDocumentLabPdfSummary,
        name: 'aiDocumentLabPdfSummary',
        parentNavigatorKey: rootKey,
        builder: (context, state) => const AiPdfSummaryScreen(),
      ),
      GoRoute(
        path: AppRoutes.aiDocumentLabChatPdf,
        name: 'aiDocumentLabChatPdf',
        parentNavigatorKey: rootKey,
        builder: (context, state) => const AiChatPdfScreen(),
      ),
      GoRoute(
        path: AppRoutes.aiDocumentLabKeyPoints,
        name: 'aiDocumentLabKeyPoints',
        parentNavigatorKey: rootKey,
        builder: (context, state) => const AiKeyPointsScreen(),
      ),
      GoRoute(
        path: AppRoutes.aiDocumentLabResumeBuilder,
        name: 'aiDocumentLabResumeBuilder',
        parentNavigatorKey: rootKey,
        builder: (context, state) => const AiResumeBuilderScreen(),
      ),
      GoRoute(
        path: AppRoutes.aiDocumentLabResumeAnalyzer,
        name: 'aiDocumentLabResumeAnalyzer',
        parentNavigatorKey: rootKey,
        builder: (context, state) => const AiResumeAnalyzerScreen(),
      ),
      GoRoute(
        path: AppRoutes.aiDocumentLabJobMatcher,
        name: 'aiDocumentLabJobMatcher',
        parentNavigatorKey: rootKey,
        builder: (context, state) => const AiJobMatcherScreen(),
      ),
      GoRoute(
        path: AppRoutes.aiDocumentLabCoverLetter,
        name: 'aiDocumentLabCoverLetter',
        parentNavigatorKey: rootKey,
        builder: (context, state) => const AiCoverLetterScreen(),
      ),
      GoRoute(
        path: AppRoutes.aiDocumentLabStudyNotes,
        name: 'aiDocumentLabStudyNotes',
        parentNavigatorKey: rootKey,
        builder: (context, state) => const AiStudyNotesScreen(),
      ),
      GoRoute(
        path: AppRoutes.aiDocumentLabNotesToQuiz,
        name: 'aiDocumentLabNotesToQuiz',
        parentNavigatorKey: rootKey,
        builder: (context, state) => const AiNotesToQuizScreen(),
      ),
      GoRoute(
        path: AppRoutes.aiDocumentLabFlashcards,
        name: 'aiDocumentLabFlashcards',
        parentNavigatorKey: rootKey,
        builder: (context, state) => const AiFlashcardsScreen(),
      ),
      GoRoute(
        path: AppRoutes.aiDocumentLabAssignmentHelper,
        name: 'aiDocumentLabAssignmentHelper',
        parentNavigatorKey: rootKey,
        builder: (context, state) => const AiAssignmentHelperScreen(),
      ),
      GoRoute(
        path: AppRoutes.aiDocumentLabSimplifier,
        name: 'aiDocumentLabSimplifier',
        parentNavigatorKey: rootKey,
        builder: (context, state) => const AiDocumentSimplifierScreen(),
      ),
      GoRoute(
        path: AppRoutes.aiDocumentLabTranslator,
        name: 'aiDocumentLabTranslator',
        parentNavigatorKey: rootKey,
        builder: (context, state) => const AiDocumentTranslatorScreen(),
      ),
      GoRoute(
        path: AppRoutes.aiDocumentLabMeetingSummary,
        name: 'aiDocumentLabMeetingSummary',
        parentNavigatorKey: rootKey,
        builder: (context, state) => const AiMeetingSummaryScreen(),
      ),
      GoRoute(
        path: AppRoutes.aiDocumentLabInvoiceGenerator,
        name: 'aiDocumentLabInvoiceGenerator',
        parentNavigatorKey: rootKey,
        builder: (context, state) => const AiInvoiceGeneratorScreen(),
      ),
      GoRoute(
        path: AppRoutes.guides,
        name: 'guides',
        parentNavigatorKey: rootKey,
        builder: (context, state) => const GuidesScreen(),
      ),
      GoRoute(
        path: AppRoutes.guideCategoryPattern,
        name: 'guideCategory',
        parentNavigatorKey: rootKey,
        builder: (context, state) {
          final rawPlatform = state.pathParameters['platform'] ?? '';
          return GuidesScreen(
            initialPlatform: GuidePlatform.fromApi(rawPlatform),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.guideDetailPattern,
        name: 'guideDetail',
        parentNavigatorKey: rootKey,
        builder: (context, state) =>
            GuideDetailScreen(slug: state.pathParameters['slug'] ?? ''),
      ),
      GoRoute(
        path: AppRoutes.designSystem,
        name: 'designSystem',
        parentNavigatorKey: rootKey,
        builder: (context, state) => const DesignSystemPreviewScreen(),
      ),
    ],
    errorBuilder: (context, state) =>
        NotFoundScreen(location: state.uri.toString()),
  );
}

/// Backend API path constants synchronized with `backend/API_CONTRACT.md`.
abstract final class ApiEndpoints {
  // Root health endpoints (mounted at rootBaseUrl, outside /api/v1)
  static const String healthLive = '/health/live';
  static const String healthReady = '/health/ready';

  // Authentication (/api/v1/auth)
  static const String register = '/auth/register';
  static const String login = '/auth/login';
  static const String refresh = '/auth/refresh';
  static const String logout = '/auth/logout';
  static const String account = '/auth/account';

  // Users & Preferences (/api/v1/users)
  static const String currentUser = '/users/me';
  static const String userPreferences = '/users/me/preferences';

  // Dynamic Catalog (/api/v1/catalog)
  static const String catalogBootstrap = '/catalog/bootstrap';
  static const String catalogCategories = '/catalog/categories';
  static const String catalogTools = '/catalog/tools';
  static const String catalogFlags = '/catalog/flags';

  // User Sync (/api/v1/sync)
  static const String syncFavorites = '/sync/favorites';
  static const String syncHistory = '/sync/history';
  static const String syncNotes = '/sync/notes';
  static const String syncNotesBatch = '/sync/notes/batch';
  static const String syncNotesSync = '/sync/notes/sync';

  // Recovery Guides (/api/v1/guides)
  static const String guides = '/guides';
  static const String guidesCategories = '/guides/categories';
  static const String guidesBrowse = '/guides/browse';
  static const String guidesMyBookmarks = '/guides/me/bookmarks';
  static const String guidesMyProgress = '/guides/me/progress';
  static const String guideBySlug = '/guides/{slug}';
  static const String guideBookmark = '/guides/{slug}/bookmark';
  static const String guideProgress = '/guides/{slug}/progress';

  // Entertainment Media (/api/v1/media)
  static const String mediaCategories = '/media/categories';
  static const String mediaItems = '/media/items';
  static const String mediaItemDownload = '/media/items/{item_id}/download';

  // Offers & Recharge (/api/v1/offers)
  static const String offers = '/offers';
  static const String offerClick = '/offers/{offer_id}/click';

  // Notifications (/api/v1/notifications)
  static const String notificationDevices = '/notifications/devices';
  static const String notifications = '/notifications';
  static const String notificationRead =
      '/notifications/{notification_id}/read';

  // AI Utilities (/api/v1/ai)
  static const String aiCredits = '/ai/credits';
  static const String aiSummarize = '/ai/summarize';
  static const String aiTranslate = '/ai/translate';
  static const String aiGrammar = '/ai/grammar';
  static const String aiCaption = '/ai/caption';
  static const String aiEmailWriter = '/ai/email-writer';

  // AI Document Lab (/api/v1/ai/document)
  static const String aiDocumentFeatures = '/ai/document/features';
  static const String aiDocumentPdfSummary = '/ai/document/pdf-summary';
  static const String aiDocumentJobById = '/ai/document/jobs/{job_id}';

  // DailyVibe (/api/v1/daily-vibe)
  static const String dailyVibeFeed = '/daily-vibe/feed';
  static const String dailyVibeRandom = '/daily-vibe/random';
  static const String dailyVibeCategories = '/daily-vibe/categories';
  static const String dailyVibeQuoteById = '/daily-vibe/quotes/{id}';
  static const String dailyVibeGenerate = '/daily-vibe/generate';
  static const String dailyVibeQuoteReport = '/daily-vibe/quotes/{id}/report';

  /// Endpoints that must never trigger access-token refresh or attach Bearer auth.
  static const Set<String> refreshExcludedPaths = {login, register, refresh};

  /// Normalizes a request path and checks whether it is excluded from refresh.
  static bool isRefreshExcluded(String requestPath) {
    final normalized = _normalizePath(requestPath);
    return refreshExcludedPaths.any(
      (excluded) =>
          normalized == excluded || normalized.endsWith('/api/v1$excluded'),
    );
  }

  static String _normalizePath(String rawPath) {
    final uri = Uri.tryParse(rawPath);
    final path = uri?.path ?? rawPath;
    if (path.length > 1 && path.endsWith('/')) {
      return path.substring(0, path.length - 1);
    }
    return path;
  }
}

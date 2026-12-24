/// Centralized route path and route name constants for TechHub+.
abstract final class AppRoutes {
  static const String root = '/';
  static const String home = '/home';
  static const String explore = '/explore';
  static const String favorites = '/favorites';
  static const String profile = '/profile';

  // Authentication routes
  static const String login = '/login';
  static const String register = '/register';

  // Nested / secondary routes
  static const String accountSegment = 'account';
  static const String settingsSegment = 'settings';
  static const String historySegment = 'history';
  static const String privacySegment = 'privacy';
  static const String termsSegment = 'terms';
  static const String aboutSegment = 'about';

  static const String accountDetails = '/profile/account';
  static const String appSettings = '/profile/settings';
  static const String executionHistory = '/profile/history';
  static const String privacyPolicy = '/profile/privacy';
  static const String termsAndConditions = '/profile/terms';
  static const String aboutTechHub = '/profile/about';

  // Deep-link utility & preview routes
  static const String toolDetailPattern = '/tools/:slug';
  static const String qrHistory = '/qr-history';
  static const String dailyVibe = '/daily-vibe';
  static const String dailyVibeFavorites = '/daily-vibe/favorites';
  static const String dailyVibeDesigner = '/daily-vibe/designer';
  static const String dailyVibeSettings = '/daily-vibe/settings';
  static const String dailyVibeAi = '/daily-vibe/ai';
  static const String dailyVibeTemplates = '/daily-vibe/templates';
  static const String dailyVibeQuoteDetailPattern = '/daily-vibe/quotes/:id';
  static const String aiDocumentLab = '/ai-document-lab';
  static const String aiDocumentLabPdfSummary = '/ai-document-lab/pdf-summary';
  static const String guides = '/guides';
  static const String guideCategoryPattern = '/guides/category/:platform';
  static const String guideDetailPattern = '/guides/:slug';
  static const String designSystem = '/design-system';

  static String toolDetailPath(String slug) => '/tools/$slug';

  static String dailyVibeQuoteDetailPath(String id) =>
      '/daily-vibe/quotes/$id';

  static String guideCategoryPath(String platform) =>
      '/guides/category/$platform';

  static String guideDetailPath(String slug) => '/guides/$slug';
}

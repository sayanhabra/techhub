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
  static const String categoryDetailPattern = '/categories/:slug';
  static const String toolDetailPattern = '/tools/:slug';
  static const String qrHistory = '/qr-history';
  static const String dailyVibe = '/daily-vibe';
  static const String dailyVibeFavorites = '/daily-vibe/favorites';
  static const String dailyVibeDesigner = '/daily-vibe/designer';
  static const String dailyVibeSettings = '/daily-vibe/settings';
  static const String dailyVibeAi = '/daily-vibe/ai';
  static const String dailyVibeTemplates = '/daily-vibe/templates';
  static const String dailyVibeQuoteDetailPattern = '/daily-vibe/quotes/:id';
  static const String aiWritingLab = '/ai-writing-lab';
  static const String aiWritingHistory = '/ai-writing-lab/history';
  static const String aiProductivityLab = '/ai-productivity-lab';
  static const String aiProductivityTool = '$aiProductivityLab/:tool';
  static String productivityToolPath(String id) => '$aiProductivityLab/$id';
  static const String aiVisionStudio = '/ai-vision-studio';
  static const String aiVisionHistory = '/ai-vision-studio/history';
  static const String aiVisionFavorites = '/ai-vision-studio/favorites';
  static const String aiDocumentLab = '/ai-document-lab';
  static const String aiDocumentLabPdfSummary = '/ai-document-lab/pdf-summary';
  static const String aiDocumentLabChatPdf = '/ai-document-lab/chat-pdf';
  static const String aiDocumentLabKeyPoints = '/ai-document-lab/key-points';
  static const String aiDocumentLabResumeBuilder =
      '/ai-document-lab/resume-builder';
  static const String aiDocumentLabResumeAnalyzer =
      '/ai-document-lab/resume-analyzer';
  static const String aiDocumentLabJobMatcher =
      '/ai-document-lab/job-matcher';
  static const String aiDocumentLabCoverLetter =
      '/ai-document-lab/cover-letter';
  static const String aiDocumentLabStudyNotes = '/ai-document-lab/study-notes';
  static const String aiDocumentLabNotesToQuiz =
      '/ai-document-lab/notes-to-quiz';
  static const String aiDocumentLabFlashcards = '/ai-document-lab/flashcards';
  static const String aiDocumentLabAssignmentHelper =
      '/ai-document-lab/assignment-helper';
  static const String aiDocumentLabSimplifier = '/ai-document-lab/simplifier';
  static const String aiDocumentLabTranslator = '/ai-document-lab/translator';
  static const String aiDocumentLabMeetingSummary =
      '/ai-document-lab/meeting-summary';
  static const String aiDocumentLabInvoiceGenerator =
      '/ai-document-lab/invoice-generator';
  static const String guides = '/guides';
  static const String guideCategoryPattern = '/guides/category/:platform';
  static const String guideDetailPattern = '/guides/:slug';
  static const String designSystem = '/design-system';

  static String categoryDetailPath(String slug) => '/categories/$slug';

  static String toolDetailPath(String slug) => '/tools/$slug';

  static String dailyVibeQuoteDetailPath(String id) => '/daily-vibe/quotes/$id';

  static String guideCategoryPath(String platform) =>
      '/guides/category/$platform';

  static String guideDetailPath(String slug) => '/guides/$slug';
}

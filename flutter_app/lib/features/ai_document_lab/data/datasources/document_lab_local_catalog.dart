import 'package:techhub_app/features/ai_document_lab/domain/entities/document_lab_catalog.dart';

/// Local offline fallback catalog mirroring the backend definition.
///
/// All 15 planned tools default to [DocumentLabAvailability.comingSoon] with
/// `routeId: null` so unavailable workflows cannot be navigated to or billed.
abstract final class DocumentLabLocalCatalog {
  static const String moduleFlagKey = 'ai_document_lab_enabled';
  static const String version = '14.2.0';
  static const String pdfSummaryRoute = '/ai-document-lab/pdf-summary';

  static const Set<String> allToolIds = {
    'ai-doc-pdf-summary',
    'ai-doc-chat-pdf',
    'ai-doc-key-points',
    'ai-doc-resume-builder',
    'ai-doc-resume-analyzer',
    'ai-doc-job-matcher',
    'ai-doc-cover-letter',
    'ai-doc-notes-generator',
    'ai-doc-notes-to-quiz',
    'ai-doc-flashcards',
    'ai-doc-assignment-helper',
    'ai-doc-translator',
    'ai-doc-meeting-summary',
    'ai-doc-simplifier',
    'ai-doc-invoice-generator',
  };

  static const List<DocumentLabCategory> categories = [
    DocumentLabCategory(
      categoryId: 'pdf_intelligence',
      titleKey: 'aiDocLabCatPdfTitle',
      descriptionKey: 'aiDocLabCatPdfDesc',
      iconName: 'ai_document_assistant',
      accentHex: '#243B80',
      sortOrder: 10,
      toolCount: 3,
    ),
    DocumentLabCategory(
      categoryId: 'resume_career',
      titleKey: 'aiDocLabCatCareerTitle',
      descriptionKey: 'aiDocLabCatCareerDesc',
      iconName: 'work_outline',
      accentHex: '#14B8A6',
      sortOrder: 20,
      toolCount: 4,
    ),
    DocumentLabCategory(
      categoryId: 'study_learning',
      titleKey: 'aiDocLabCatStudyTitle',
      descriptionKey: 'aiDocLabCatStudyDesc',
      iconName: 'school_outlined',
      accentHex: '#4263EB',
      sortOrder: 30,
      toolCount: 4,
    ),
    DocumentLabCategory(
      categoryId: 'business_documents',
      titleKey: 'aiDocLabCatBusinessTitle',
      descriptionKey: 'aiDocLabCatBusinessDesc',
      iconName: 'business_center_outlined',
      accentHex: '#F59E0B',
      sortOrder: 40,
      toolCount: 4,
    ),
  ];

  static const List<DocumentLabTool> tools = [
    // PDF Intelligence (3)
    DocumentLabTool(
      toolId: 'ai-doc-pdf-summary',
      categoryId: 'pdf_intelligence',
      titleKey: 'aiDocLabToolPdfSummaryTitle',
      descriptionKey: 'aiDocLabToolPdfSummaryDesc',
      iconName: 'ai_summarizer',
      featureFlagKey: 'ai_doc_pdf_summary_enabled',
      availability: DocumentLabAvailability.available,
      isPremium: false,
      requiresAuth: true,
      creditConfigRef: 'ai_document.pdf_summary',
      sortOrder: 10,
      routeId: pdfSummaryRoute,
    ),
    DocumentLabTool(
      toolId: 'ai-doc-chat-pdf',
      categoryId: 'pdf_intelligence',
      titleKey: 'aiDocLabToolChatPdfTitle',
      descriptionKey: 'aiDocLabToolChatPdfDesc',
      iconName: 'ai_document_assistant',
      featureFlagKey: 'ai_doc_chat_pdf_enabled',
      availability: DocumentLabAvailability.comingSoon,
      isPremium: true,
      requiresAuth: true,
      creditConfigRef: 'ai_document.chat_pdf',
      sortOrder: 20,
    ),
    DocumentLabTool(
      toolId: 'ai-doc-key-points',
      categoryId: 'pdf_intelligence',
      titleKey: 'aiDocLabToolKeyPointsTitle',
      descriptionKey: 'aiDocLabToolKeyPointsDesc',
      iconName: 'checklist',
      featureFlagKey: 'ai_doc_key_points_enabled',
      availability: DocumentLabAvailability.comingSoon,
      isPremium: false,
      requiresAuth: true,
      creditConfigRef: 'ai_document.key_points',
      sortOrder: 30,
    ),
    // Resume & Career (4)
    DocumentLabTool(
      toolId: 'ai-doc-resume-builder',
      categoryId: 'resume_career',
      titleKey: 'aiDocLabToolResumeBuilderTitle',
      descriptionKey: 'aiDocLabToolResumeBuilderDesc',
      iconName: 'badge_outlined',
      featureFlagKey: 'ai_doc_resume_builder_enabled',
      availability: DocumentLabAvailability.comingSoon,
      isPremium: false,
      requiresAuth: true,
      creditConfigRef: 'ai_document.resume_builder',
      sortOrder: 10,
    ),
    DocumentLabTool(
      toolId: 'ai-doc-resume-analyzer',
      categoryId: 'resume_career',
      titleKey: 'aiDocLabToolResumeAnalyzerTitle',
      descriptionKey: 'aiDocLabToolResumeAnalyzerDesc',
      iconName: 'analytics_outlined',
      featureFlagKey: 'ai_doc_resume_analyzer_enabled',
      availability: DocumentLabAvailability.comingSoon,
      isPremium: true,
      requiresAuth: true,
      creditConfigRef: 'ai_document.resume_analyzer',
      sortOrder: 20,
    ),
    DocumentLabTool(
      toolId: 'ai-doc-job-matcher',
      categoryId: 'resume_career',
      titleKey: 'aiDocLabToolJobMatcherTitle',
      descriptionKey: 'aiDocLabToolJobMatcherDesc',
      iconName: 'compare_arrows',
      featureFlagKey: 'ai_doc_job_matcher_enabled',
      availability: DocumentLabAvailability.comingSoon,
      isPremium: true,
      requiresAuth: true,
      creditConfigRef: 'ai_document.job_matcher',
      sortOrder: 30,
    ),
    DocumentLabTool(
      toolId: 'ai-doc-cover-letter',
      categoryId: 'resume_career',
      titleKey: 'aiDocLabToolCoverLetterTitle',
      descriptionKey: 'aiDocLabToolCoverLetterDesc',
      iconName: 'ai_writing',
      featureFlagKey: 'ai_doc_cover_letter_enabled',
      availability: DocumentLabAvailability.comingSoon,
      isPremium: false,
      requiresAuth: true,
      creditConfigRef: 'ai_document.cover_letter',
      sortOrder: 40,
    ),
    // Study & Learning (4)
    DocumentLabTool(
      toolId: 'ai-doc-notes-generator',
      categoryId: 'study_learning',
      titleKey: 'aiDocLabToolNotesGenTitle',
      descriptionKey: 'aiDocLabToolNotesGenDesc',
      iconName: 'edit_note',
      featureFlagKey: 'ai_doc_notes_generator_enabled',
      availability: DocumentLabAvailability.comingSoon,
      isPremium: false,
      requiresAuth: true,
      creditConfigRef: 'ai_document.notes_generator',
      sortOrder: 10,
    ),
    DocumentLabTool(
      toolId: 'ai-doc-notes-to-quiz',
      categoryId: 'study_learning',
      titleKey: 'aiDocLabToolQuizTitle',
      descriptionKey: 'aiDocLabToolQuizDesc',
      iconName: 'quiz_outlined',
      featureFlagKey: 'ai_doc_notes_to_quiz_enabled',
      availability: DocumentLabAvailability.comingSoon,
      isPremium: false,
      requiresAuth: true,
      creditConfigRef: 'ai_document.notes_to_quiz',
      sortOrder: 20,
    ),
    DocumentLabTool(
      toolId: 'ai-doc-flashcards',
      categoryId: 'study_learning',
      titleKey: 'aiDocLabToolFlashcardsTitle',
      descriptionKey: 'aiDocLabToolFlashcardsDesc',
      iconName: 'style_outlined',
      featureFlagKey: 'ai_doc_flashcards_enabled',
      availability: DocumentLabAvailability.comingSoon,
      isPremium: false,
      requiresAuth: true,
      creditConfigRef: 'ai_document.flashcards',
      sortOrder: 30,
    ),
    DocumentLabTool(
      toolId: 'ai-doc-assignment-helper',
      categoryId: 'study_learning',
      titleKey: 'aiDocLabToolAssignmentTitle',
      descriptionKey: 'aiDocLabToolAssignmentDesc',
      iconName: 'ai_assistant',
      featureFlagKey: 'ai_doc_assignment_helper_enabled',
      availability: DocumentLabAvailability.comingSoon,
      isPremium: true,
      requiresAuth: true,
      creditConfigRef: 'ai_document.assignment_helper',
      sortOrder: 40,
    ),
    // Business Documents (4)
    DocumentLabTool(
      toolId: 'ai-doc-translator',
      categoryId: 'business_documents',
      titleKey: 'aiDocLabToolTranslatorTitle',
      descriptionKey: 'aiDocLabToolTranslatorDesc',
      iconName: 'ai_translation',
      featureFlagKey: 'ai_doc_translator_enabled',
      availability: DocumentLabAvailability.comingSoon,
      isPremium: false,
      requiresAuth: true,
      creditConfigRef: 'ai_document.translator',
      sortOrder: 10,
    ),
    DocumentLabTool(
      toolId: 'ai-doc-meeting-summary',
      categoryId: 'business_documents',
      titleKey: 'aiDocLabToolMeetingSummaryTitle',
      descriptionKey: 'aiDocLabToolMeetingSummaryDesc',
      iconName: 'groups_outlined',
      featureFlagKey: 'ai_doc_meeting_summary_enabled',
      availability: DocumentLabAvailability.comingSoon,
      isPremium: true,
      requiresAuth: true,
      creditConfigRef: 'ai_document.meeting_summary',
      sortOrder: 20,
    ),
    DocumentLabTool(
      toolId: 'ai-doc-simplifier',
      categoryId: 'business_documents',
      titleKey: 'aiDocLabToolSimplifierTitle',
      descriptionKey: 'aiDocLabToolSimplifierDesc',
      iconName: 'auto_fix_high_outlined',
      featureFlagKey: 'ai_doc_simplifier_enabled',
      availability: DocumentLabAvailability.comingSoon,
      isPremium: false,
      requiresAuth: true,
      creditConfigRef: 'ai_document.simplifier',
      sortOrder: 30,
    ),
    DocumentLabTool(
      toolId: 'ai-doc-invoice-generator',
      categoryId: 'business_documents',
      titleKey: 'aiDocLabToolInvoiceTitle',
      descriptionKey: 'aiDocLabToolInvoiceDesc',
      iconName: 'receipt_long_outlined',
      featureFlagKey: 'ai_doc_invoice_generator_enabled',
      availability: DocumentLabAvailability.comingSoon,
      isPremium: true,
      requiresAuth: true,
      creditConfigRef: 'ai_document.invoice_generator',
      sortOrder: 40,
    ),
  ];

  static DocumentLabFeaturesCatalog buildCatalog({
    Map<String, bool> featureFlags = const <String, bool>{},
  }) {
    final moduleEnabled = featureFlags[moduleFlagKey] ?? true;
    final resolvedTools = tools
        .map((tool) {
          if (!moduleEnabled) {
            return tool.copyWith(availability: DocumentLabAvailability.disabled);
          }
          if (featureFlags[tool.featureFlagKey] == false) {
            return tool.copyWith(availability: DocumentLabAvailability.disabled);
          }
          return tool;
        })
        .toList(growable: false);

    return DocumentLabFeaturesCatalog(
      moduleEnabled: moduleEnabled,
      moduleFlagKey: moduleFlagKey,
      version: version,
      categories: categories,
      tools: resolvedTools,
      isFromRemote: false,
    );
  }
}

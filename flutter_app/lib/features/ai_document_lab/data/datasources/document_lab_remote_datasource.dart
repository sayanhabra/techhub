import 'package:dio/dio.dart';
import 'package:techhub_app/core/network/api_endpoints.dart';
import 'package:techhub_app/core/network/retry_interceptor.dart';
import 'package:techhub_app/features/ai_document_lab/data/models/chat_pdf_dto.dart';
import 'package:techhub_app/features/ai_document_lab/data/models/document_lab_catalog_dto.dart';
import 'package:techhub_app/features/ai_document_lab/data/models/key_points_dto.dart';
import 'package:techhub_app/features/ai_document_lab/data/models/pdf_summary_dto.dart';
import 'package:techhub_app/features/ai_document_lab/domain/entities/assignment_simplifier_entities.dart';
import 'package:techhub_app/features/ai_document_lab/domain/entities/career_tools_entities.dart';
import 'package:techhub_app/features/ai_document_lab/domain/entities/invoice_entities.dart';
import 'package:techhub_app/features/ai_document_lab/domain/entities/chat_pdf_entities.dart';
import 'package:techhub_app/features/ai_document_lab/domain/entities/document_lab_activity.dart';
import 'package:techhub_app/features/ai_document_lab/domain/entities/document_lab_catalog.dart';
import 'package:techhub_app/features/ai_document_lab/domain/entities/key_points_entities.dart';
import 'package:techhub_app/features/ai_document_lab/domain/entities/pdf_summary_entities.dart';
import 'package:techhub_app/features/ai_document_lab/domain/entities/resume_entities.dart';
import 'package:techhub_app/features/ai_document_lab/domain/entities/study_tools_entities.dart';
import 'package:techhub_app/features/ai_document_lab/domain/entities/translator_meeting_entities.dart';

/// Dio-based remote datasource for AI Document Lab catalog, PDF Summary, and credits.
class DocumentLabRemoteDatasource {
  const DocumentLabRemoteDatasource(this._dio);

  final Dio _dio;

  Future<DocumentLabFeaturesCatalog> fetchFeatures() async {
    final response = await _dio.get<Map<String, dynamic>>(
      ApiEndpoints.aiDocumentFeatures,
    );
    return DocumentLabCatalogDto.fromJson(response.data ?? const {});
  }

  /// Reuses the existing authenticated `/api/v1/ai/credits` endpoint.
  Future<DocumentLabCreditSummary> fetchCreditBalance() async {
    final response = await _dio.get<Map<String, dynamic>>(
      ApiEndpoints.aiCredits,
    );
    return DocumentLabCreditSummary.fromJson(response.data ?? const {});
  }

  /// Explicitly uploads a validated PDF for AI summarization.
  ///
  /// Never called automatically upon file selection. Uses caller-owned
  /// [CancelToken] and disables automatic retries to avoid duplicate billing.
  Future<PdfSummaryResult> summarizePdf({
    required SelectedPdfDocument document,
    required PdfSummaryConfig config,
    CancelToken? cancelToken,
  }) async {
    final formData = FormData.fromMap({
      'file': await MultipartFile.fromFile(
        document.filePath,
        filename: document.fileName,
        contentType: DioMediaType('application', 'pdf'),
      ),
      'summary_mode': config.mode.apiValue,
      'output_language': config.outputLanguageCode,
      if (config.customInstruction.trim().isNotEmpty)
        'custom_instruction': config.customInstruction.trim(),
    });

    final response = await _dio.post<Map<String, dynamic>>(
      ApiEndpoints.aiDocumentPdfSummary,
      data: formData,
      cancelToken: cancelToken,
      options: Options(
        receiveTimeout: const Duration(seconds: 90),
        sendTimeout: const Duration(seconds: 60),
        extra: const {RetryInterceptor.disableRetryExtra: true},
      ),
    );
    return PdfSummaryDto.fromJson(response.data ?? const {});
  }

  Future<Map<String, dynamic>> fetchJobStatus(String jobId) async {
    final path = ApiEndpoints.aiDocumentJobById.replaceAll('{job_id}', jobId);
    final response = await _dio.get<Map<String, dynamic>>(path);
    return response.data ?? const {};
  }

  /// Explicitly uploads a validated PDF to start a Chat with PDF session.
  Future<ChatPdfSession> createChatSession({
    required SelectedPdfDocument document,
    CancelToken? cancelToken,
  }) async {
    final formData = FormData.fromMap({
      'file': await MultipartFile.fromFile(
        document.filePath,
        filename: document.fileName,
        contentType: DioMediaType('application', 'pdf'),
      ),
    });

    final response = await _dio.post<Map<String, dynamic>>(
      ApiEndpoints.aiDocumentChatSessions,
      data: formData,
      cancelToken: cancelToken,
      options: Options(
        receiveTimeout: const Duration(seconds: 90),
        sendTimeout: const Duration(seconds: 60),
        extra: const {RetryInterceptor.disableRetryExtra: true},
      ),
    );
    return ChatPdfDto.createSessionFromJson(response.data ?? const {});
  }

  /// Sends a grounded question against an active Chat with PDF session.
  ///
  /// Disables automatic retries to prevent duplicate billing on transient drops.
  Future<ChatPdfTurnResult> sendChatMessage({
    required String sessionId,
    required String question,
    required String outputLanguageCode,
    CancelToken? cancelToken,
  }) async {
    final path = ApiEndpoints.aiDocumentChatSessionMessages.replaceAll(
      '{session_id}',
      sessionId,
    );
    final response = await _dio.post<Map<String, dynamic>>(
      path,
      data: {
        'question': question,
        'output_language': outputLanguageCode,
      },
      cancelToken: cancelToken,
      options: Options(
        receiveTimeout: const Duration(seconds: 90),
        sendTimeout: const Duration(seconds: 30),
        extra: const {RetryInterceptor.disableRetryExtra: true},
      ),
    );
    return ChatPdfDto.turnResultFromJson(response.data ?? const {});
  }

  /// Restores metadata and conversation history for a user-owned chat session.
  Future<ChatPdfSessionDetail> fetchChatSession(String sessionId) async {
    final path = ApiEndpoints.aiDocumentChatSessionById.replaceAll(
      '{session_id}',
      sessionId,
    );
    final response = await _dio.get<Map<String, dynamic>>(path);
    return ChatPdfDto.sessionDetailFromJson(response.data ?? const {});
  }

  /// Deletes a user-owned chat session and purges its server-side chunks.
  Future<void> deleteChatSession(String sessionId) async {
    final path = ApiEndpoints.aiDocumentChatSessionById.replaceAll(
      '{session_id}',
      sessionId,
    );
    await _dio.delete<Map<String, dynamic>>(path);
  }

  /// Extracts structured important points from a PDF, pasted text, or active session.
  ///
  /// Disables automatic retries to avoid duplicate billing on transient drops.
  Future<ExtractPointsResult> extractPoints({
    required ExtractionInputType inputType,
    required List<ExtractionMode> modes,
    required String outputLanguageCode,
    SelectedPdfDocument? document,
    String? pastedText,
    String? sessionId,
    String? customInstruction,
    CancelToken? cancelToken,
  }) async {
    final map = <String, dynamic>{
      'input_type': inputType.apiValue,
      'modes': modes.map((m) => m.apiValue).join(','),
      'output_language': outputLanguageCode,
      if (customInstruction != null && customInstruction.trim().isNotEmpty)
        'custom_instruction': customInstruction.trim(),
      if (inputType == ExtractionInputType.text && pastedText != null)
        'text': pastedText,
      if (inputType == ExtractionInputType.documentSession && sessionId != null)
        'session_id': sessionId,
    };

    if (inputType == ExtractionInputType.pdf && document != null) {
      map['file'] = await MultipartFile.fromFile(
        document.filePath,
        filename: document.fileName,
        contentType: DioMediaType('application', 'pdf'),
      );
    }

    final response = await _dio.post<Map<String, dynamic>>(
      ApiEndpoints.aiDocumentExtractPoints,
      data: FormData.fromMap(map),
      cancelToken: cancelToken,
      options: Options(
        receiveTimeout: const Duration(seconds: 90),
        sendTimeout: const Duration(seconds: 60),
        extra: const {RetryInterceptor.disableRetryExtra: true},
      ),
    );
    return KeyPointsDto.fromJson(response.data ?? const {});
  }

  /// Requests an optional, editable AI suggestion for a resume field.
  ///
  /// Disables automatic retries to avoid duplicate billing.
  Future<ResumeAssistSuggestion> requestResumeAssist({
    required ResumeAssistAction action,
    required String inputText,
    required String outputLanguageCode,
    String? targetRole,
    String? contextHint,
    CancelToken? cancelToken,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      ApiEndpoints.aiDocumentResumeAssist,
      data: {
        'action': action.apiValue,
        'input_text': inputText,
        'output_language': outputLanguageCode,
        if (targetRole != null && targetRole.trim().isNotEmpty)
          'target_role': targetRole.trim(),
        if (contextHint != null && contextHint.trim().isNotEmpty)
          'context_hint': contextHint.trim(),
      },
      cancelToken: cancelToken,
      options: Options(
        receiveTimeout: const Duration(seconds: 60),
        sendTimeout: const Duration(seconds: 30),
        extra: const {RetryInterceptor.disableRetryExtra: true},
      ),
    );
    return ResumeAssistSuggestion.fromJson(response.data ?? const {});
  }

  /// Feature A: Analyze a resume (PDF or text).
  Future<ResumeAnalysisResult> analyzeResume({
    required String outputLanguageCode,
    SelectedPdfDocument? document,
    String? resumeText,
    String? targetRole,
  }) async {
    final map = <String, dynamic>{
      'output_language': outputLanguageCode,
      if (targetRole != null && targetRole.trim().isNotEmpty)
        'target_role': targetRole.trim(),
      if (resumeText != null && resumeText.trim().isNotEmpty)
        'resume_text': resumeText.trim(),
    };
    if (document != null) {
      map['file'] = await MultipartFile.fromFile(
        document.filePath,
        filename: document.fileName,
        contentType: DioMediaType('application', 'pdf'),
      );
    }
    final response = await _dio.post<Map<String, dynamic>>(
      ApiEndpoints.aiDocumentResumeAnalyze,
      data: FormData.fromMap(map),
      options: Options(
        receiveTimeout: const Duration(seconds: 90),
        sendTimeout: const Duration(seconds: 60),
        extra: const {RetryInterceptor.disableRetryExtra: true},
      ),
    );
    return ResumeAnalysisResult.fromJson(response.data ?? const {});
  }

  /// Feature B: Compare a resume (PDF or text) against a job description.
  Future<JobMatchResult> matchResumeToJob({
    required String jobDescription,
    required String outputLanguageCode,
    SelectedPdfDocument? document,
    String? resumeText,
    String? targetRole,
  }) async {
    final map = <String, dynamic>{
      'job_description': jobDescription.trim(),
      'output_language': outputLanguageCode,
      if (targetRole != null && targetRole.trim().isNotEmpty)
        'target_role': targetRole.trim(),
      if (resumeText != null && resumeText.trim().isNotEmpty)
        'resume_text': resumeText.trim(),
    };
    if (document != null) {
      map['file'] = await MultipartFile.fromFile(
        document.filePath,
        filename: document.fileName,
        contentType: DioMediaType('application', 'pdf'),
      );
    }
    final response = await _dio.post<Map<String, dynamic>>(
      ApiEndpoints.aiDocumentResumeMatchJob,
      data: FormData.fromMap(map),
      options: Options(
        receiveTimeout: const Duration(seconds: 90),
        sendTimeout: const Duration(seconds: 60),
        extra: const {RetryInterceptor.disableRetryExtra: true},
      ),
    );
    return JobMatchResult.fromJson(response.data ?? const {});
  }

  /// Feature C: Generate an editable cover letter strictly from supplied details.
  Future<CoverLetterResult> generateCoverLetter({
    required String fullName,
    required String targetJobTitle,
    required String companyName,
    required String jobDescription,
    required CoverLetterTone tone,
    required CoverLetterLength length,
    required String outputLanguageCode,
    String relevantSkills = '',
    String experience = '',
    String resumeContext = '',
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      ApiEndpoints.aiDocumentResumeCoverLetter,
      data: {
        'full_name': fullName.trim(),
        'target_job_title': targetJobTitle.trim(),
        'company_name': companyName.trim(),
        'job_description': jobDescription.trim(),
        'relevant_skills': relevantSkills.trim(),
        'experience': experience.trim(),
        'resume_context': resumeContext.trim(),
        'tone': tone.apiValue,
        'length': length.apiValue,
        'output_language': outputLanguageCode,
      },
      options: Options(
        receiveTimeout: const Duration(seconds: 90),
        sendTimeout: const Duration(seconds: 30),
        extra: const {RetryInterceptor.disableRetryExtra: true},
      ),
    );
    return CoverLetterResult.fromJson(response.data ?? const {});
  }

  /// Feature A (Study): Generate structured study notes from PDF, text, or topic.
  Future<SavedStudyNote> generateStudyNotes({
    required StudyNoteStyle noteStyle,
    required String outputLanguageCode,
    SelectedPdfDocument? document,
    String? text,
    String? topic,
  }) async {
    final map = <String, dynamic>{
      'note_style': noteStyle.apiValue,
      'output_language': outputLanguageCode,
      if (text != null && text.trim().isNotEmpty) 'text': text.trim(),
      if (topic != null && topic.trim().isNotEmpty) 'topic': topic.trim(),
    };
    if (document != null) {
      map['file'] = await MultipartFile.fromFile(
        document.filePath,
        filename: document.fileName,
        contentType: DioMediaType('application', 'pdf'),
      );
    }
    final response = await _dio.post<Map<String, dynamic>>(
      ApiEndpoints.aiDocumentStudyNotes,
      data: FormData.fromMap(map),
      options: Options(
        receiveTimeout: const Duration(seconds: 90),
        sendTimeout: const Duration(seconds: 60),
        extra: const {RetryInterceptor.disableRetryExtra: true},
      ),
    );
    return SavedStudyNote.fromJson(response.data ?? const {});
  }

  /// Feature B (Study): Generate validated quiz questions from PDF or notes.
  Future<QuizSetResult> generateStudyQuiz({
    required int questionCount,
    required QuizDifficulty difficulty,
    required QuizQuestionType questionType,
    required String outputLanguageCode,
    SelectedPdfDocument? document,
    String? text,
    String? topicFocus,
  }) async {
    final map = <String, dynamic>{
      'question_count': questionCount,
      'difficulty': difficulty.apiValue,
      'question_type': questionType.apiValue,
      'output_language': outputLanguageCode,
      if (text != null && text.trim().isNotEmpty) 'text': text.trim(),
      if (topicFocus != null && topicFocus.trim().isNotEmpty)
        'topic_focus': topicFocus.trim(),
    };
    if (document != null) {
      map['file'] = await MultipartFile.fromFile(
        document.filePath,
        filename: document.fileName,
        contentType: DioMediaType('application', 'pdf'),
      );
    }
    final response = await _dio.post<Map<String, dynamic>>(
      ApiEndpoints.aiDocumentStudyQuiz,
      data: FormData.fromMap(map),
      options: Options(
        receiveTimeout: const Duration(seconds: 90),
        sendTimeout: const Duration(seconds: 60),
        extra: const {RetryInterceptor.disableRetryExtra: true},
      ),
    );
    return QuizSetResult.fromJson(response.data ?? const {});
  }

  /// Feature C (Study): Generate deduplicated flashcards from PDF or notes.
  Future<({String deckTitle, List<StudyFlashcard> cards, String disclaimer, bool isMock})>
  generateStudyFlashcards({
    required int cardCount,
    required FlashcardType cardType,
    required String outputLanguageCode,
    SelectedPdfDocument? document,
    String? text,
  }) async {
    final map = <String, dynamic>{
      'card_count': cardCount,
      'card_type': cardType.apiValue,
      'output_language': outputLanguageCode,
      if (text != null && text.trim().isNotEmpty) 'text': text.trim(),
    };
    if (document != null) {
      map['file'] = await MultipartFile.fromFile(
        document.filePath,
        filename: document.fileName,
        contentType: DioMediaType('application', 'pdf'),
      );
    }
    final response = await _dio.post<Map<String, dynamic>>(
      ApiEndpoints.aiDocumentStudyFlashcards,
      data: FormData.fromMap(map),
      options: Options(
        receiveTimeout: const Duration(seconds: 90),
        sendTimeout: const Duration(seconds: 60),
        extra: const {RetryInterceptor.disableRetryExtra: true},
      ),
    );
    final data = response.data ?? const <String, dynamic>{};
    final rawCards = data['cards'] as List<dynamic>? ?? const [];
    return (
      deckTitle: data['deck_title'] as String? ?? 'Flashcard Deck',
      cards: rawCards
          .whereType<Map<String, dynamic>>()
          .map(StudyFlashcard.fromJson)
          .toList(growable: false),
      disclaimer: data['disclaimer'] as String? ?? '',
      isMock: data['is_mock'] as bool? ?? false,
    );
  }

  /// Phase 14.8 Feature A: Guided AI Assignment Helper.
  Future<AssignmentHelpResult> requestAssignmentHelp({
    required AssignmentMode mode,
    required EducationLevel educationLevel,
    required String outputLanguageCode,
    String? subject,
    String? questionText,
    String? userDraft,
    SelectedPdfDocument? document,
  }) async {
    final map = <String, dynamic>{
      'mode': mode.apiValue,
      'education_level': educationLevel.apiValue,
      'output_language': outputLanguageCode,
      if (subject != null && subject.trim().isNotEmpty)
        'subject': subject.trim(),
      if (questionText != null && questionText.trim().isNotEmpty)
        'question_text': questionText.trim(),
      if (userDraft != null && userDraft.trim().isNotEmpty)
        'user_draft': userDraft.trim(),
    };
    if (document != null) {
      map['file'] = await MultipartFile.fromFile(
        document.filePath,
        filename: document.fileName,
        contentType: DioMediaType('application', 'pdf'),
      );
    }
    final response = await _dio.post<Map<String, dynamic>>(
      ApiEndpoints.aiDocumentAssignmentHelp,
      data: FormData.fromMap(map),
      options: Options(
        receiveTimeout: const Duration(seconds: 90),
        sendTimeout: const Duration(seconds: 60),
        extra: const {RetryInterceptor.disableRetryExtra: true},
      ),
    );
    return AssignmentHelpResult.fromJson(response.data ?? const {});
  }

  /// Phase 14.8 Feature B: Plain-language AI Document Simplifier.
  Future<DocumentSimplifyResult> simplifyDocument({
    required SimplificationLevel simplificationLevel,
    required String outputLanguageCode,
    String? text,
    SelectedPdfDocument? document,
  }) async {
    final map = <String, dynamic>{
      'simplification_level': simplificationLevel.apiValue,
      'output_language': outputLanguageCode,
      if (text != null && text.trim().isNotEmpty) 'text': text.trim(),
    };
    if (document != null) {
      map['file'] = await MultipartFile.fromFile(
        document.filePath,
        filename: document.fileName,
        contentType: DioMediaType('application', 'pdf'),
      );
    }
    final response = await _dio.post<Map<String, dynamic>>(
      ApiEndpoints.aiDocumentSimplify,
      data: FormData.fromMap(map),
      options: Options(
        receiveTimeout: const Duration(seconds: 90),
        sendTimeout: const Duration(seconds: 60),
        extra: const {RetryInterceptor.disableRetryExtra: true},
      ),
    );
    return DocumentSimplifyResult.fromJson(response.data ?? const {});
  }

  /// Phase 14.9 Feature A: Chunk-aware AI Document Translator.
  Future<DocumentTranslateResult> translateDocument({
    required String sourceLanguage,
    required String targetLanguage,
    required TranslationFormality formality,
    bool preserveTerms = true,
    bool preserveStructure = true,
    String? customInstruction,
    String? text,
    SelectedPdfDocument? document,
  }) async {
    final map = <String, dynamic>{
      'source_language': sourceLanguage,
      'target_language': targetLanguage,
      'formality': formality.apiValue,
      'preserve_terms': preserveTerms,
      'preserve_structure': preserveStructure,
      if (customInstruction != null && customInstruction.trim().isNotEmpty)
        'custom_instruction': customInstruction.trim(),
      if (text != null && text.trim().isNotEmpty) 'text': text.trim(),
    };
    if (document != null) {
      map['file'] = await MultipartFile.fromFile(
        document.filePath,
        filename: document.fileName,
        contentType: DioMediaType('application', 'pdf'),
      );
    }
    final response = await _dio.post<Map<String, dynamic>>(
      ApiEndpoints.aiDocumentTranslate,
      data: FormData.fromMap(map),
      options: Options(
        receiveTimeout: const Duration(seconds: 90),
        sendTimeout: const Duration(seconds: 60),
        extra: const {RetryInterceptor.disableRetryExtra: true},
      ),
    );
    return DocumentTranslateResult.fromJson(response.data ?? const {});
  }

  /// Phase 14.9 Feature B: Structured AI Meeting Summary.
  Future<MeetingSummaryResult> summarizeMeeting({
    required String meetingTitle,
    required String outputLanguageCode,
    String? meetingDate,
    String? participants,
    String? contextNote,
    String? transcriptText,
    SelectedPdfDocument? document,
  }) async {
    final map = <String, dynamic>{
      'meeting_title': meetingTitle.trim().isEmpty
          ? 'Meeting Notes'
          : meetingTitle.trim(),
      'output_language': outputLanguageCode,
      if (meetingDate != null && meetingDate.trim().isNotEmpty)
        'meeting_date': meetingDate.trim(),
      if (participants != null && participants.trim().isNotEmpty)
        'participants': participants.trim(),
      if (contextNote != null && contextNote.trim().isNotEmpty)
        'context_note': contextNote.trim(),
      if (transcriptText != null && transcriptText.trim().isNotEmpty)
        'transcript_text': transcriptText.trim(),
    };
    if (document != null) {
      map['file'] = await MultipartFile.fromFile(
        document.filePath,
        filename: document.fileName,
        contentType: DioMediaType('application', 'pdf'),
      );
    }
    final response = await _dio.post<Map<String, dynamic>>(
      ApiEndpoints.aiDocumentMeetingSummary,
      data: FormData.fromMap(map),
      options: Options(
        receiveTimeout: const Duration(seconds: 90),
        sendTimeout: const Duration(seconds: 60),
        extra: const {RetryInterceptor.disableRetryExtra: true},
      ),
    );
    return MeetingSummaryResult.fromJson(response.data ?? const {});
  }

  /// Phase 14.10: Optional invoice wording assistant (no financial math).
  Future<({String suggestionText, String disclaimer, bool isMock})>
  requestInvoiceAssist({
    required InvoiceAssistAction action,
    required String inputText,
    required String outputLanguageCode,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      ApiEndpoints.aiDocumentInvoiceAssist,
      data: {
        'action': action.apiValue,
        'input_text': inputText.trim(),
        'output_language': outputLanguageCode,
      },
      options: Options(
        receiveTimeout: const Duration(seconds: 60),
        sendTimeout: const Duration(seconds: 30),
        extra: const {RetryInterceptor.disableRetryExtra: true},
      ),
    );
    final data = response.data ?? const <String, dynamic>{};
    return (
      suggestionText: data['suggestion_text'] as String? ?? '',
      disclaimer: data['disclaimer'] as String? ?? '',
      isMock: data['is_mock'] as bool? ?? false,
    );
  }
}

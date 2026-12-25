import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:techhub_app/core/network/api_exceptions.dart';
import 'package:techhub_app/core/providers/shared_preferences_provider.dart';
import 'package:techhub_app/features/ai_document_lab/domain/entities/chat_pdf_entities.dart';
import 'package:techhub_app/features/ai_document_lab/domain/entities/pdf_summary_entities.dart';
import 'package:techhub_app/features/ai_document_lab/presentation/controllers/pdf_summary_controller.dart';
import 'package:techhub_app/features/ai_document_lab/presentation/providers/document_lab_providers.dart';
import 'package:techhub_app/features/auth/presentation/controllers/auth_controller.dart';
import 'package:techhub_app/features/history/presentation/controllers/history_controller.dart';
import 'package:techhub_app/features/pdf_tools/core/exceptions/pdf_processing_exception.dart';

const String kChatPdfToolId = 'ai-doc-chat-pdf';
const String kChatPdfRecentSessionKey = 'ai_doc_chat_pdf_recent_session_v1';

/// Riverpod controller orchestrating Chat with PDF selection, session creation,
/// grounded Q&A turns, session restoration, expiration handling, and cleanup.
class ChatPdfController extends Notifier<ChatPdfState> {
  CancelToken? _activeCancelToken;

  @override
  ChatPdfState build() {
    ref.onDispose(() {
      _activeCancelToken?.cancel('Controller disposed');
      _activeCancelToken = null;
    });
    return ChatPdfState(recentSession: _loadRecentSession());
  }

  ChatPdfRecentSession? _loadRecentSession() {
    try {
      final prefs = ref.read(sharedPreferencesProvider);
      final raw = prefs.getString(kChatPdfRecentSessionKey);
      if (raw == null || raw.isEmpty) return null;
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return null;
      final recent = ChatPdfRecentSession.fromJson(decoded);
      if (recent.sessionId.isEmpty || recent.isLikelyExpired) {
        prefs.remove(kChatPdfRecentSessionKey);
        return null;
      }
      return recent;
    } catch (_) {
      return null;
    }
  }

  Future<void> _saveRecentSession(ChatPdfSession session) async {
    final recent = ChatPdfRecentSession(
      sessionId: session.sessionId,
      fileName: session.fileName,
      pageCount: session.pageCount,
      expiresAt: session.expiresAt,
    );
    try {
      final prefs = ref.read(sharedPreferencesProvider);
      await prefs.setString(
        kChatPdfRecentSessionKey,
        jsonEncode(recent.toJson()),
      );
    } catch (_) {
      // Non-fatal metadata cache failure.
    }
    if (ref.mounted) {
      state = state.copyWith(recentSession: recent);
    }
  }

  Future<void> _clearRecentSession() async {
    try {
      final prefs = ref.read(sharedPreferencesProvider);
      await prefs.remove(kChatPdfRecentSessionKey);
    } catch (_) {
      // Non-fatal.
    }
    if (ref.mounted) {
      state = state.copyWith(clearRecentSession: true);
    }
  }

  void setOutputLanguageCode(String code) {
    if (code == 'en' || code == 'bn' || code == 'hi') {
      state = state.copyWith(outputLanguageCode: code);
    }
  }

  /// Selects and validates a PDF locally. NEVER uploads automatically.
  Future<void> pickPdf() async {
    if (state.step == ChatPdfStep.processing ||
        state.step == ChatPdfStep.picking) {
      return;
    }

    state = state.copyWith(step: ChatPdfStep.picking, clearError: true);

    try {
      final fileService = ref.read(documentLabPdfFileServiceProvider);
      final picked = await fileService.pickPdfFiles(allowMultiple: false);
      if (!ref.mounted) return;

      if (picked.isEmpty) {
        state = state.copyWith(
          step: state.selectedDocument != null
              ? ChatPdfStep.readyToProcess
              : ChatPdfStep.idle,
          clearError: true,
        );
        return;
      }

      final file = picked.first;
      final metadataService = ref.read(documentLabPdfMetadataServiceProvider);

      int? pageCount;
      bool isEncrypted = false;
      int sizeBytes = file.sizeBytes ?? 0;

      try {
        final doc = await metadataService.inspectDocument(
          file.path,
          includePageDetails: false,
        );
        pageCount = doc.pageCount;
        isEncrypted = doc.isEncrypted;
        sizeBytes = doc.fileSizeBytes;
      } on PdfProcessingException catch (pdfError) {
        if (!ref.mounted) return;
        final isEncryptionIssue =
            pdfError.code == PdfErrorCode.passwordRequired ||
            pdfError.code == PdfErrorCode.incorrectPassword;
        if (isEncryptionIssue) {
          isEncrypted = true;
          if (sizeBytes <= 0) {
            sizeBytes = await fileService.getFileSizeBytes(file.path);
          }
        } else {
          state = state.copyWith(
            step: ChatPdfStep.error,
            errorMessage: pdfError.userMessage,
            errorCode: pdfError.code.name,
            clearDocument: true,
          );
          return;
        }
      }

      if (!ref.mounted) return;
      final selected = SelectedPdfDocument(
        filePath: file.path,
        fileName: file.name,
        fileSizeBytes: sizeBytes,
        pageCount: pageCount,
        isEncrypted: isEncrypted,
      );

      state = state.copyWith(
        step: ChatPdfStep.readyToProcess,
        selectedDocument: selected,
        clearSession: true,
        messages: const [],
        clearUsage: true,
        clearError: true,
        clearFailedQuestion: true,
      );
    } catch (_) {
      if (!ref.mounted) return;
      state = state.copyWith(
        step: ChatPdfStep.error,
        errorMessage: 'Unable to open the selected PDF. Please try again.',
        errorCode: 'PICK_FAILED',
      );
    }
  }

  /// Removes the selected PDF before processing.
  void clearSelectedDocument() {
    _cancelActiveRequest();
    state = state.copyWith(
      step: ChatPdfStep.idle,
      clearDocument: true,
      clearError: true,
      clearFailedQuestion: true,
    );
  }

  /// Explicitly uploads the selected PDF to create a chat session.
  Future<void> startSession() async {
    final doc = state.selectedDocument;
    if (doc == null || state.step == ChatPdfStep.processing) return;

    if (doc.isEncrypted) {
      state = state.copyWith(
        step: ChatPdfStep.error,
        errorMessage:
            'Password-protected PDFs cannot be processed yet. Please unlock it first.',
        errorCode: 'PDF_ENCRYPTED',
      );
      return;
    }

    if (doc.fileSizeBytes > kPdfSummaryMaxUploadBytes) {
      state = state.copyWith(
        step: ChatPdfStep.error,
        errorMessage: 'PDF exceeds the 10 MB upload limit.',
        errorCode: 'FILE_TOO_LARGE',
      );
      return;
    }

    final isAuthenticated = ref.read(authControllerProvider).isAuthenticated;
    if (!isAuthenticated) {
      state = state.copyWith(
        step: ChatPdfStep.error,
        errorMessage: 'Sign in required to start a Chat with PDF session.',
        errorCode: 'AUTH_REQUIRED',
      );
      return;
    }

    _cancelActiveRequest();
    final cancelToken = CancelToken();
    _activeCancelToken = cancelToken;

    state = state.copyWith(
      step: ChatPdfStep.processing,
      clearError: true,
      clearFailedQuestion: true,
    );

    try {
      final session = await ref
          .read(documentLabRemoteDatasourceProvider)
          .createChatSession(document: doc, cancelToken: cancelToken);
      if (!ref.mounted) return;
      _activeCancelToken = null;

      await _saveRecentSession(session);
      if (!ref.mounted) return;

      state = state.copyWith(
        step: ChatPdfStep.chatting,
        session: session,
        messages: const [],
        clearUsage: true,
        clearError: true,
      );

      // Record non-sensitive activity in existing Drift history.
      await ref
          .read(historyControllerProvider.notifier)
          .recordSuccess(
            slug: kChatPdfToolId,
            toolName: 'Chat with PDF',
            summary:
                '${session.fileName} — ${session.pageCount} page(s) indexed for grounded Q&A',
          );
    } on DioException catch (dioError) {
      if (CancelToken.isCancel(dioError)) {
        if (ref.mounted) {
          state = state.copyWith(
            step: ChatPdfStep.readyToProcess,
            clearError: true,
          );
        }
        return;
      }
      _activeCancelToken = null;
      if (!ref.mounted) return;
      final apiError = _extractApiException(dioError);
      state = state.copyWith(
        step: ChatPdfStep.error,
        errorMessage: apiError.message,
        errorCode: apiError.code,
      );
    } catch (_) {
      _activeCancelToken = null;
      if (!ref.mounted) return;
      state = state.copyWith(
        step: ChatPdfStep.error,
        errorMessage: 'Failed to process the PDF for chat. Please try again.',
        errorCode: 'SESSION_CREATE_FAILED',
      );
    }
  }

  /// Restores an existing server-side session from metadata cache.
  Future<void> restoreSession(String sessionId) async {
    if (sessionId.isEmpty || state.step == ChatPdfStep.processing) return;

    final isAuthenticated = ref.read(authControllerProvider).isAuthenticated;
    if (!isAuthenticated) {
      state = state.copyWith(
        step: ChatPdfStep.error,
        errorMessage: 'Sign in required to restore your document session.',
        errorCode: 'AUTH_REQUIRED',
      );
      return;
    }

    state = state.copyWith(step: ChatPdfStep.processing, clearError: true);

    try {
      final detail = await ref
          .read(documentLabRemoteDatasourceProvider)
          .fetchChatSession(sessionId);
      if (!ref.mounted) return;

      await _saveRecentSession(detail.session);
      if (!ref.mounted) return;

      state = state.copyWith(
        step: ChatPdfStep.chatting,
        session: detail.session,
        messages: detail.messages,
        clearError: true,
        clearFailedQuestion: true,
      );
    } on DioException catch (dioError) {
      if (!ref.mounted) return;
      final statusCode = dioError.response?.statusCode;
      if (statusCode == 404) {
        await _clearRecentSession();
        if (!ref.mounted) return;
        state = state.copyWith(
          step: ChatPdfStep.expired,
          clearSession: true,
          errorMessage:
              'This document session has expired on the server. Upload the PDF again to continue.',
          errorCode: 'SESSION_EXPIRED',
        );
        return;
      }
      final apiError = _extractApiException(dioError);
      state = state.copyWith(
        step: ChatPdfStep.error,
        errorMessage: apiError.message,
        errorCode: apiError.code,
      );
    } catch (_) {
      if (!ref.mounted) return;
      state = state.copyWith(
        step: ChatPdfStep.error,
        errorMessage: 'Could not restore the document session.',
        errorCode: 'RESTORE_FAILED',
      );
    }
  }

  /// Sends a grounded question against the active session.
  ///
  /// Never auto-retries billed POSTs; exposes explicit [retryFailedQuestion].
  Future<void> sendMessage(String rawQuestion) async {
    final question = rawQuestion.trim();
    final session = state.session;
    if (question.isEmpty || session == null || state.isSending) return;

    final isAuthenticated = ref.read(authControllerProvider).isAuthenticated;
    if (!isAuthenticated) {
      state = state.copyWith(
        errorMessage: 'Sign in required to send questions.',
        errorCode: 'AUTH_REQUIRED',
      );
      return;
    }

    _cancelActiveRequest();
    final cancelToken = CancelToken();
    _activeCancelToken = cancelToken;

    final optimisticId = 'pending-${DateTime.now().microsecondsSinceEpoch}';
    final optimisticMessage = ChatPdfMessage(
      messageId: optimisticId,
      role: ChatPdfMessageRole.user,
      content: question,
      createdAt: DateTime.now(),
    );

    final previousMessages = state.messages
        .where((m) => !m.isFailed || m.content != question)
        .toList(growable: false);

    state = state.copyWith(
      messages: [...previousMessages, optimisticMessage],
      isSending: true,
      clearError: true,
      clearFailedQuestion: true,
    );

    try {
      final turn = await ref
          .read(documentLabRemoteDatasourceProvider)
          .sendChatMessage(
            sessionId: session.sessionId,
            question: question,
            outputLanguageCode: state.outputLanguageCode,
            cancelToken: cancelToken,
          );
      if (!ref.mounted) return;
      _activeCancelToken = null;

      final finalized = [
        ...previousMessages,
        turn.userMessage,
        turn.assistantMessage,
      ];
      state = state.copyWith(
        messages: finalized,
        isSending: false,
        lastUsage: turn.usage,
        clearError: true,
        clearFailedQuestion: true,
      );
    } on DioException catch (dioError) {
      _activeCancelToken = null;
      if (!ref.mounted) return;

      if (CancelToken.isCancel(dioError)) {
        state = state.copyWith(
          messages: previousMessages,
          isSending: false,
          clearError: true,
        );
        return;
      }

      if (dioError.response?.statusCode == 404) {
        await _clearRecentSession();
        if (!ref.mounted) return;
        state = state.copyWith(
          step: ChatPdfStep.expired,
          messages: previousMessages,
          isSending: false,
          errorMessage:
              'This document session expired. Please upload the PDF again.',
          errorCode: 'SESSION_EXPIRED',
        );
        return;
      }

      final apiError = _extractApiException(dioError);
      state = state.copyWith(
        messages: [
          ...previousMessages,
          optimisticMessage.copyWith(isFailed: true),
        ],
        isSending: false,
        errorMessage: apiError.message,
        errorCode: apiError.code,
        failedQuestion: question,
      );
    } catch (_) {
      _activeCancelToken = null;
      if (!ref.mounted) return;
      state = state.copyWith(
        messages: [
          ...previousMessages,
          optimisticMessage.copyWith(isFailed: true),
        ],
        isSending: false,
        errorMessage: 'Failed to get an answer. Tap retry to try again.',
        errorCode: 'MESSAGE_FAILED',
        failedQuestion: question,
      );
    }
  }

  /// Retries the most recently failed question explicitly.
  Future<void> retryFailedQuestion() async {
    final question = state.failedQuestion;
    if (question == null || question.isEmpty) return;
    await sendMessage(question);
  }

  /// Clears visible conversation messages locally (keeps session ready if user restarts).
  void clearConversation() {
    state = state.copyWith(
      messages: const [],
      clearError: true,
      clearFailedQuestion: true,
    );
  }

  /// Cancels any active upload or question request.
  void cancelActiveRequest() {
    _cancelActiveRequest();
  }

  /// Deletes the server-side session (best-effort) and resets to document picker.
  Future<void> startNewDocument() async {
    _cancelActiveRequest();
    final sessionId = state.session?.sessionId;
    await _clearRecentSession();

    if (sessionId != null && sessionId.isNotEmpty) {
      try {
        await ref
            .read(documentLabRemoteDatasourceProvider)
            .deleteChatSession(sessionId);
      } catch (_) {
        // Non-fatal: server TTL will also expire the session automatically.
      }
    }

    if (!ref.mounted) return;
    state = const ChatPdfState();
  }

  void _cancelActiveRequest() {
    final token = _activeCancelToken;
    _activeCancelToken = null;
    if (token != null && !token.isCancelled) {
      token.cancel('Cancelled by user');
    }
  }

  ({String message, String code}) _extractApiException(DioException error) {
    final inner = error.error;
    if (inner is ApiException) {
      return (message: inner.message, code: inner.errorCode);
    }
    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        error.type == DioExceptionType.sendTimeout) {
      return (
        message: 'The request timed out. Please check your connection.',
        code: 'TIMEOUT',
      );
    }
    if (error.type == DioExceptionType.connectionError) {
      return (
        message: 'You appear to be offline or the server is unreachable.',
        code: 'OFFLINE',
      );
    }
    final statusCode = error.response?.statusCode;
    final data = error.response?.data;
    if (data is Map<String, dynamic>) {
      final errObj = data['error'];
      if (errObj is Map<String, dynamic>) {
        final msg = errObj['message'] as String?;
        final code = errObj['code'] as String?;
        if (msg != null && msg.isNotEmpty) {
          return (message: msg, code: code ?? 'API_ERROR');
        }
      }
    }
    return (
      message: statusCode != null
          ? 'Server error ($statusCode). Please try again.'
          : 'Unable to reach AI Document Lab.',
      code: statusCode != null ? 'HTTP_$statusCode' : 'NETWORK_ERROR',
    );
  }
}

final chatPdfControllerProvider =
    NotifierProvider<ChatPdfController, ChatPdfState>(ChatPdfController.new);

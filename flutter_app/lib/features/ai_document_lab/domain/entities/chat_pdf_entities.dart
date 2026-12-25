import 'package:flutter/foundation.dart';
import 'package:techhub_app/features/ai_document_lab/domain/entities/pdf_summary_entities.dart';

/// Lifecycle states for the Chat with PDF workspace.
enum ChatPdfStep {
  idle,
  picking,
  readyToProcess,
  processing,
  chatting,
  expired,
  error,
}

enum ChatPdfMessageRole {
  user,
  assistant;

  static ChatPdfMessageRole fromApi(String? value) {
    return value == 'assistant'
        ? ChatPdfMessageRole.assistant
        : ChatPdfMessageRole.user;
  }
}

/// Sanitized document excerpt reference attached to an assistant answer.
@immutable
class ChatPdfSourceReference {
  const ChatPdfSourceReference({
    required this.startPage,
    required this.endPage,
    this.pageNumbers = const [],
    this.snippet = '',
  });

  final int startPage;
  final int endPage;
  final List<int> pageNumbers;
  final String snippet;

  String get pageLabel {
    if (pageNumbers.length == 1) return 'p. ${pageNumbers.first}';
    if (startPage == endPage) return 'p. $startPage';
    return 'p. $startPage–$endPage';
  }
}

/// Single conversation message inside a Chat with PDF session.
@immutable
class ChatPdfMessage {
  const ChatPdfMessage({
    required this.messageId,
    required this.role,
    required this.content,
    required this.createdAt,
    this.sources = const [],
    this.citedPages = const [],
    this.insufficientContext = false,
    this.isMock = false,
    this.isFailed = false,
  });

  final String messageId;
  final ChatPdfMessageRole role;
  final String content;
  final DateTime createdAt;
  final List<ChatPdfSourceReference> sources;
  final List<int> citedPages;
  final bool insufficientContext;
  final bool isMock;
  final bool isFailed;

  ChatPdfMessage copyWith({bool? isFailed}) {
    return ChatPdfMessage(
      messageId: messageId,
      role: role,
      content: content,
      createdAt: createdAt,
      sources: sources,
      citedPages: citedPages,
      insufficientContext: insufficientContext,
      isMock: isMock,
      isFailed: isFailed ?? this.isFailed,
    );
  }
}

/// Non-sensitive metadata for an active server-side Chat with PDF session.
@immutable
class ChatPdfSession {
  const ChatPdfSession({
    required this.sessionId,
    required this.fileName,
    required this.fileSizeBytes,
    required this.pageCount,
    required this.extractedChars,
    required this.chunkCount,
    required this.retrievalMode,
    required this.createdAt,
    required this.expiresAt,
    this.isScannedLikely = false,
    this.ocrUsed = false,
    this.wasTruncated = false,
    this.warnings = const [],
  });

  final String sessionId;
  final String fileName;
  final int fileSizeBytes;
  final int pageCount;
  final int extractedChars;
  final int chunkCount;
  final String retrievalMode;
  final bool isScannedLikely;
  final bool ocrUsed;
  final bool wasTruncated;
  final List<String> warnings;
  final DateTime createdAt;
  final DateTime expiresAt;

  String get formattedSize {
    if (fileSizeBytes < 1024) return '$fileSizeBytes B';
    if (fileSizeBytes < 1024 * 1024) {
      return '${(fileSizeBytes / 1024).toStringAsFixed(1)} KB';
    }
    return '${(fileSizeBytes / (1024 * 1024)).toStringAsFixed(2)} MB';
  }
}

/// Lightweight local cache entry for session restoration (metadata only).
@immutable
class ChatPdfRecentSession {
  const ChatPdfRecentSession({
    required this.sessionId,
    required this.fileName,
    required this.pageCount,
    required this.expiresAt,
  });

  final String sessionId;
  final String fileName;
  final int pageCount;
  final DateTime expiresAt;

  bool get isLikelyExpired => DateTime.now().isAfter(expiresAt);

  Map<String, dynamic> toJson() => {
    'session_id': sessionId,
    'file_name': fileName,
    'page_count': pageCount,
    'expires_at': expiresAt.toIso8601String(),
  };

  factory ChatPdfRecentSession.fromJson(Map<String, dynamic> json) {
    return ChatPdfRecentSession(
      sessionId: json['session_id'] as String? ?? '',
      fileName: json['file_name'] as String? ?? 'document.pdf',
      pageCount: (json['page_count'] as num?)?.toInt() ?? 0,
      expiresAt:
          DateTime.tryParse(json['expires_at'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
    );
  }
}

/// Usage metadata returned after answering a question.
@immutable
class ChatPdfUsage {
  const ChatPdfUsage({
    required this.provider,
    required this.modelName,
    required this.isMock,
    required this.promptVersion,
    required this.retrievalMode,
    required this.chunksRetrieved,
    required this.creditsCharged,
    required this.creditsRemaining,
  });

  final String provider;
  final String modelName;
  final bool isMock;
  final String promptVersion;
  final String retrievalMode;
  final int chunksRetrieved;
  final int creditsCharged;
  final int creditsRemaining;
}

@immutable
class ChatPdfTurnResult {
  const ChatPdfTurnResult({
    required this.sessionId,
    required this.userMessage,
    required this.assistantMessage,
    required this.usage,
  });

  final String sessionId;
  final ChatPdfMessage userMessage;
  final ChatPdfMessage assistantMessage;
  final ChatPdfUsage usage;
}

@immutable
class ChatPdfSessionDetail {
  const ChatPdfSessionDetail({
    required this.session,
    required this.messages,
  });

  final ChatPdfSession session;
  final List<ChatPdfMessage> messages;
}

/// Immutable state driving the Chat with PDF screen.
@immutable
class ChatPdfState {
  const ChatPdfState({
    this.step = ChatPdfStep.idle,
    this.selectedDocument,
    this.session,
    this.messages = const [],
    this.isSending = false,
    this.outputLanguageCode = 'en',
    this.lastUsage,
    this.errorMessage,
    this.errorCode,
    this.failedQuestion,
    this.recentSession,
  });

  final ChatPdfStep step;
  final SelectedPdfDocument? selectedDocument;
  final ChatPdfSession? session;
  final List<ChatPdfMessage> messages;
  final bool isSending;
  final String outputLanguageCode;
  final ChatPdfUsage? lastUsage;
  final String? errorMessage;
  final String? errorCode;
  final String? failedQuestion;
  final ChatPdfRecentSession? recentSession;

  bool get hasMockMessages =>
      (lastUsage?.isMock ?? false) || messages.any((m) => m.isMock);

  ChatPdfState copyWith({
    ChatPdfStep? step,
    SelectedPdfDocument? selectedDocument,
    bool clearDocument = false,
    ChatPdfSession? session,
    bool clearSession = false,
    List<ChatPdfMessage>? messages,
    bool? isSending,
    String? outputLanguageCode,
    ChatPdfUsage? lastUsage,
    bool clearUsage = false,
    String? errorMessage,
    String? errorCode,
    bool clearError = false,
    String? failedQuestion,
    bool clearFailedQuestion = false,
    ChatPdfRecentSession? recentSession,
    bool clearRecentSession = false,
  }) {
    return ChatPdfState(
      step: step ?? this.step,
      selectedDocument: clearDocument
          ? null
          : (selectedDocument ?? this.selectedDocument),
      session: clearSession ? null : (session ?? this.session),
      messages: messages ?? this.messages,
      isSending: isSending ?? this.isSending,
      outputLanguageCode: outputLanguageCode ?? this.outputLanguageCode,
      lastUsage: clearUsage ? null : (lastUsage ?? this.lastUsage),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      errorCode: clearError ? null : (errorCode ?? this.errorCode),
      failedQuestion: clearFailedQuestion
          ? null
          : (failedQuestion ?? this.failedQuestion),
      recentSession: clearRecentSession
          ? null
          : (recentSession ?? this.recentSession),
    );
  }
}

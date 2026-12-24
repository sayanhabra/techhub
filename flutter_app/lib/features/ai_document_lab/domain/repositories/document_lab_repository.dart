import 'package:techhub_app/features/ai_document_lab/domain/entities/document_lab_catalog.dart';

/// Repository contract for fetching AI Document Lab catalog & availability metadata.
abstract interface class DocumentLabRepository {
  /// Returns the latest catalog merged with remote feature flags when reachable,
  /// or the local coming-soon fallback catalog when offline.
  Future<DocumentLabFeaturesCatalog> loadCatalog({bool forceRefresh = false});

  /// Returns the local fallback catalog synchronously for instant offline rendering.
  DocumentLabFeaturesCatalog getLocalCatalog();
}

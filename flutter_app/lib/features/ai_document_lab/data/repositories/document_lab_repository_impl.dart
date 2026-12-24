import 'package:techhub_app/features/ai_document_lab/data/datasources/document_lab_local_catalog.dart';
import 'package:techhub_app/features/ai_document_lab/data/datasources/document_lab_remote_datasource.dart';
import 'package:techhub_app/features/ai_document_lab/domain/entities/document_lab_catalog.dart';
import 'package:techhub_app/features/ai_document_lab/domain/repositories/document_lab_repository.dart';

/// Merges backend catalog availability with existing global feature flags
/// and safe offline fallback metadata.
class DocumentLabRepositoryImpl implements DocumentLabRepository {
  DocumentLabRepositoryImpl({
    required DocumentLabRemoteDatasource remoteDatasource,
    required Map<String, bool> Function() readGlobalFeatureFlags,
  }) : _remoteDatasource = remoteDatasource,
       _readGlobalFeatureFlags = readGlobalFeatureFlags;

  final DocumentLabRemoteDatasource _remoteDatasource;
  final Map<String, bool> Function() _readGlobalFeatureFlags;

  DocumentLabFeaturesCatalog? _cachedCatalog;

  @override
  DocumentLabFeaturesCatalog getLocalCatalog() {
    return DocumentLabLocalCatalog.buildCatalog(
      featureFlags: _readGlobalFeatureFlags(),
    );
  }

  @override
  Future<DocumentLabFeaturesCatalog> loadCatalog({
    bool forceRefresh = false,
  }) async {
    if (!forceRefresh && _cachedCatalog != null) {
      return _cachedCatalog!;
    }

    final globalFlags = _readGlobalFeatureFlags();
    try {
      final remote = await _remoteDatasource.fetchFeatures();
      final moduleEnabled =
          remote.moduleEnabled &&
          (globalFlags[remote.moduleFlagKey] ?? true);

      final mergedTools = remote.tools
          .map((tool) {
            if (!moduleEnabled || globalFlags[tool.featureFlagKey] == false) {
              return tool.copyWith(
                availability: DocumentLabAvailability.disabled,
              );
            }
            return tool;
          })
          .toList(growable: false);

      final merged = DocumentLabFeaturesCatalog(
        moduleEnabled: moduleEnabled,
        moduleFlagKey: remote.moduleFlagKey,
        version: remote.version,
        categories: remote.categories.isNotEmpty
            ? remote.categories
            : DocumentLabLocalCatalog.categories,
        tools: mergedTools.isNotEmpty
            ? mergedTools
            : DocumentLabLocalCatalog.buildCatalog(
                featureFlags: globalFlags,
              ).tools,
        isFromRemote: true,
      );
      _cachedCatalog = merged;
      return merged;
    } catch (_) {
      final fallback = getLocalCatalog();
      _cachedCatalog = fallback;
      rethrow;
    }
  }
}

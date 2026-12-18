import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:techhub_app/core/storage/database_providers.dart';
import 'package:techhub_app/features/catalog/presentation/controllers/catalog_bootstrap_controller.dart';
import 'package:techhub_app/features/history/data/drift_history_repository.dart';
import 'package:techhub_app/features/history/data/safe_history_sanitizer.dart';
import 'package:techhub_app/features/history/domain/history_repository.dart';
import 'package:techhub_app/features/history/domain/recent_tool_entry.dart';
import 'package:techhub_app/features/history/domain/tool_execution_log.dart';
import 'package:techhub_app/features/sync/presentation/sync_controller.dart';
import 'package:techhub_app/features/tools/domain/tool_capability.dart';

part 'history_controller.g.dart';

@Riverpod(keepAlive: true)
HistoryRepository historyRepository(Ref ref) {
  return DriftHistoryRepository(
    db: ref.watch(appDatabaseProvider),
    migrator: ref.watch(legacyDataMigratorProvider),
    readOwnerUserId: () => ref.read(activeOwnerUserIdProvider),
    syncQueue: ref.watch(syncQueueRepositoryProvider),
  );
}

@riverpod
Stream<List<RecentToolEntry>> recentToolsList(Ref ref) {
  ref.watch(activeOwnerUserIdProvider);
  return ref.watch(historyRepositoryProvider).watchRecentTools(limit: 20);
}

@riverpod
Stream<List<ToolExecutionLogEntry>> executionLogsList(Ref ref) {
  ref.watch(activeOwnerUserIdProvider);
  return ref.watch(historyRepositoryProvider).watchExecutionLogs(limit: 50);
}

@Riverpod(keepAlive: true)
class HistoryController extends _$HistoryController {
  @override
  void build() {}

  Future<void> recordSuccess({
    required String slug,
    required String toolName,
    required String summary,
    int? durationMs,
  }) async {
    final bootstrap = ref
        .read(catalogBootstrapControllerProvider)
        .asData
        ?.value;
    final catalogTool = bootstrap?.findToolBySlug(slug);
    final category = catalogTool != null
        ? bootstrap?.categoryById(catalogTool.categoryId)
        : null;

    await ref
        .read(historyRepositoryProvider)
        .recordSuccess(
          slug: slug,
          toolName: toolName,
          categorySlug: category?.slug,
          categoryName: category?.name,
          safeSummary: summary,
          durationMs: durationMs,
        );
  }

  Future<void> recordFailure({
    required String slug,
    required String toolName,
    required ToolValidationCode errorCode,
    int? durationMs,
  }) async {
    await ref
        .read(historyRepositoryProvider)
        .recordFailure(
          slug: slug,
          toolName: toolName,
          safeFailureSummary: SafeHistorySanitizer.sanitizeFailureCode(
            errorCode,
          ),
          durationMs: durationMs,
        );
  }

  Future<void> clearRecentTools() {
    return ref.read(historyRepositoryProvider).clearRecentTools();
  }

  Future<void> clearExecutionLogs() {
    return ref.read(historyRepositoryProvider).clearExecutionLogs();
  }

  Future<void> clearAll() {
    return ref.read(historyRepositoryProvider).clearAll();
  }
}

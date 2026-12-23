import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:techhub_app/features/history/presentation/controllers/history_controller.dart';
import 'package:techhub_app/features/notes/domain/note_metadata.dart';
import 'package:techhub_app/features/sync/domain/sync_status.dart';
import 'package:techhub_app/features/sync/presentation/sync_controller.dart';
import 'package:techhub_app/features/tools/data/executors/digital_notes_executor.dart';
import 'package:techhub_app/features/tools/data/executors/gst_calculator_executor.dart';
import 'package:techhub_app/features/tools/data/executors/image_compress_executor.dart';
import 'package:techhub_app/features/tools/data/executors/upi_qr_executor.dart';
import 'package:techhub_app/features/tools/data/executors/wifi_qr_executor.dart';
import 'package:techhub_app/features/tools/data/image_export_service.dart';
import 'package:techhub_app/features/tools/domain/tool_capability.dart';
import 'package:techhub_app/features/tools/domain/tool_execution_result.dart';
import 'package:techhub_app/features/tools/domain/tool_input.dart';
import 'package:techhub_app/features/tools/presentation/controllers/tools_providers.dart';

part 'tool_execution_controllers.freezed.dart';
part 'tool_execution_controllers.g.dart';

@freezed
abstract class ToolRunState<TOutput extends ToolOutput>
    with _$ToolRunState<TOutput> {
  const factory ToolRunState({
    @Default(false) bool isRunning,
    TOutput? output,
    ToolValidationCode? errorCode,
  }) = _ToolRunState<TOutput>;
}

@riverpod
class GstCalculatorController extends _$GstCalculatorController {
  @override
  ToolRunState<GstCalculatorOutput> build() =>
      const ToolRunState<GstCalculatorOutput>();

  Future<void> calculate({
    required double amount,
    required double ratePercent,
    required GstCalculationMode mode,
    String? amountText,
    String? rateText,
    GstSupplyType supplyType = GstSupplyType.intraState,
    GstRoundingMode roundingMode = GstRoundingMode.halfUp,
    int decimalPlaces = 2,
    required String toolName,
  }) async {
    state = state.copyWith(isRunning: true, errorCode: null);
    final result = await ref
        .read(gstCalculatorExecutorProvider)
        .execute(
          GstCalculatorInput(
            amount: amount,
            ratePercent: ratePercent,
            mode: mode,
            amountText: amountText,
            rateText: rateText,
            supplyType: supplyType,
            roundingMode: roundingMode,
            decimalPlaces: decimalPlaces,
          ),
        );
    if (!ref.mounted) return;
    switch (result) {
      case ToolExecutionSuccess(
        :final output,
        :final summary,
        :final durationMs,
      ):
        state = ToolRunState(output: output);
        ref.read(gstSessionHistoryProvider.notifier).add(output);
        await ref
            .read(historyControllerProvider.notifier)
            .recordSuccess(
              slug: GstCalculatorExecutor.toolSlug,
              toolName: toolName,
              summary: summary,
              durationMs: durationMs,
            );
      case ToolExecutionFailure(:final code):
        state = ToolRunState(errorCode: code);
        await ref
            .read(historyControllerProvider.notifier)
            .recordFailure(
              slug: GstCalculatorExecutor.toolSlug,
              toolName: toolName,
              errorCode: code,
            );
    }
  }

  void reset() {
    state = const ToolRunState<GstCalculatorOutput>();
  }
}

@riverpod
class GstSessionHistory extends _$GstSessionHistory {
  @override
  List<GstCalculatorOutput> build() => const [];

  void add(GstCalculatorOutput entry) {
    state = [entry, ...state].take(10).toList(growable: false);
  }

  void clear() {
    state = const [];
  }
}

@riverpod
class UpiQrController extends _$UpiQrController {
  @override
  ToolRunState<QrPayloadOutput> build() =>
      const ToolRunState<QrPayloadOutput>();

  Future<void> generate({
    required String payeeUpiId,
    required String payeeName,
    double? amount,
    String? note,
    String? transactionRef,
    required String toolName,
  }) async {
    state = state.copyWith(isRunning: true, errorCode: null);
    final result = await ref
        .read(upiQrExecutorProvider)
        .execute(
          UpiQrInput(
            payeeUpiId: payeeUpiId,
            payeeName: payeeName,
            amount: amount,
            note: note,
            transactionRef: transactionRef,
          ),
        );
    if (!ref.mounted) return;
    switch (result) {
      case ToolExecutionSuccess(
        :final output,
        :final summary,
        :final durationMs,
      ):
        state = ToolRunState(output: output);
        await ref
            .read(historyControllerProvider.notifier)
            .recordSuccess(
              slug: UpiQrExecutor.toolSlug,
              toolName: toolName,
              summary: summary,
              durationMs: durationMs,
            );
      case ToolExecutionFailure(:final code):
        state = ToolRunState(errorCode: code);
        await ref
            .read(historyControllerProvider.notifier)
            .recordFailure(
              slug: UpiQrExecutor.toolSlug,
              toolName: toolName,
              errorCode: code,
            );
    }
  }

  void reset() {
    state = const ToolRunState<QrPayloadOutput>();
  }
}

@riverpod
class WifiQrController extends _$WifiQrController {
  @override
  ToolRunState<QrPayloadOutput> build() =>
      const ToolRunState<QrPayloadOutput>();

  Future<void> generate({
    required String ssid,
    required String password,
    required WifiSecurityType security,
    bool isHidden = false,
    required String toolName,
  }) async {
    state = state.copyWith(isRunning: true, errorCode: null);
    final result = await ref
        .read(wifiQrExecutorProvider)
        .execute(
          WifiQrInput(
            ssid: ssid,
            password: password,
            security: security,
            isHidden: isHidden,
          ),
        );
    if (!ref.mounted) return;
    switch (result) {
      case ToolExecutionSuccess(
        :final output,
        :final summary,
        :final durationMs,
      ):
        state = ToolRunState(output: output);
        await ref
            .read(historyControllerProvider.notifier)
            .recordSuccess(
              slug: WifiQrExecutor.toolSlug,
              toolName: toolName,
              summary: summary,
              durationMs: durationMs,
            );
      case ToolExecutionFailure(:final code):
        state = ToolRunState(errorCode: code);
        await ref
            .read(historyControllerProvider.notifier)
            .recordFailure(
              slug: WifiQrExecutor.toolSlug,
              toolName: toolName,
              errorCode: code,
            );
    }
  }

  void reset() {
    state = const ToolRunState<QrPayloadOutput>();
  }
}

@riverpod
class DigitalNotesController extends _$DigitalNotesController {
  String _searchQuery = '';
  NoteSortOrder _sortOrder = NoteSortOrder.updatedDesc;
  NoteFilterMode _filterMode = NoteFilterMode.all;
  String? _categoryFilter;

  String get searchQuery => _searchQuery;
  NoteSortOrder get sortOrder => _sortOrder;
  NoteFilterMode get filterMode => _filterMode;
  String? get categoryFilter => _categoryFilter;

  @override
  ToolRunState<DigitalNotesOutput> build() {
    ref.watch(activeOwnerUserIdProvider);
    ref.listen<SyncState>(syncControllerProvider, (prev, next) {
      if (prev?.status == SyncOverallStatus.synchronizing &&
          next.status != SyncOverallStatus.synchronizing) {
        loadNotes();
      }
    });
    Future.microtask(loadNotes);
    return const ToolRunState<DigitalNotesOutput>(isRunning: true);
  }

  Future<void> search(String query) async {
    _searchQuery = query;
    await loadNotes();
  }

  Future<void> setSortOrder(NoteSortOrder sortOrder) async {
    _sortOrder = sortOrder;
    await loadNotes();
  }

  Future<void> setFilterMode(NoteFilterMode filterMode) async {
    _filterMode = filterMode;
    await loadNotes();
  }

  Future<void> setCategoryFilter(String? category) async {
    _categoryFilter = (category == null || category.trim().isEmpty)
        ? null
        : category.trim();
    await loadNotes();
  }

  Future<void> loadNotes() async {
    final result = await ref
        .read(digitalNotesExecutorProvider)
        .execute(
          DigitalNotesInput(
            action: DigitalNoteAction.list,
            query: _searchQuery,
            sortOrder: _sortOrder,
            filterMode: _filterMode,
            categoryFilter: _categoryFilter,
          ),
        );
    if (!ref.mounted) return;
    switch (result) {
      case ToolExecutionSuccess(:final output):
        state = ToolRunState(output: output);
      case ToolExecutionFailure(:final code):
        state = ToolRunState(errorCode: code);
    }
  }

  /// Persists a note and returns the saved [LocalNote] (useful for tracking IDs after autosave).
  Future<LocalNote?> saveNoteAndReturn({
    String? id,
    required String title,
    required String content,
    bool? isPinned,
    bool? isFavorite,
    String? category,
    List<String>? tags,
    bool recordHistory = true,
    required String toolName,
  }) async {
    state = state.copyWith(isRunning: true, errorCode: null);
    final result = await ref
        .read(digitalNotesExecutorProvider)
        .execute(
          DigitalNotesInput(
            action: DigitalNoteAction.save,
            id: id,
            title: title,
            content: content,
            isPinned: isPinned,
            isFavorite: isFavorite,
            category: category,
            tags: tags,
            query: _searchQuery,
            sortOrder: _sortOrder,
            filterMode: _filterMode,
            categoryFilter: _categoryFilter,
          ),
        );
    if (!ref.mounted) return null;
    switch (result) {
      case ToolExecutionSuccess(:final output, :final durationMs):
        state = ToolRunState(output: output);
        if (recordHistory) {
          await ref
              .read(historyControllerProvider.notifier)
              .recordSuccess(
                slug: DigitalNotesExecutor.toolSlug,
                toolName: toolName,
                summary: 'Local note saved',
                durationMs: durationMs,
              );
        }
        return output.activeNote;
      case ToolExecutionFailure(:final code):
        state = state.copyWith(isRunning: false, errorCode: code);
        if (recordHistory) {
          await ref
              .read(historyControllerProvider.notifier)
              .recordFailure(
                slug: DigitalNotesExecutor.toolSlug,
                toolName: toolName,
                errorCode: code,
              );
        }
        return null;
    }
  }

  Future<bool> saveNote({
    String? id,
    required String title,
    required String content,
    bool? isPinned,
    bool? isFavorite,
    String? category,
    List<String>? tags,
    bool recordHistory = true,
    required String toolName,
  }) async {
    final saved = await saveNoteAndReturn(
      id: id,
      title: title,
      content: content,
      isPinned: isPinned,
      isFavorite: isFavorite,
      category: category,
      tags: tags,
      recordHistory: recordHistory,
      toolName: toolName,
    );
    return saved != null;
  }

  Future<void> togglePin(String id) async {
    state = state.copyWith(isRunning: true, errorCode: null);
    final result = await ref
        .read(digitalNotesExecutorProvider)
        .execute(
          DigitalNotesInput(
            action: DigitalNoteAction.togglePin,
            id: id,
            query: _searchQuery,
            sortOrder: _sortOrder,
            filterMode: _filterMode,
            categoryFilter: _categoryFilter,
          ),
        );
    if (!ref.mounted) return;
    switch (result) {
      case ToolExecutionSuccess(:final output):
        state = ToolRunState(output: output);
      case ToolExecutionFailure(:final code):
        state = state.copyWith(isRunning: false, errorCode: code);
    }
  }

  Future<void> toggleFavorite(String id) async {
    state = state.copyWith(isRunning: true, errorCode: null);
    final result = await ref
        .read(digitalNotesExecutorProvider)
        .execute(
          DigitalNotesInput(
            action: DigitalNoteAction.toggleFavorite,
            id: id,
            query: _searchQuery,
            sortOrder: _sortOrder,
            filterMode: _filterMode,
            categoryFilter: _categoryFilter,
          ),
        );
    if (!ref.mounted) return;
    switch (result) {
      case ToolExecutionSuccess(:final output):
        state = ToolRunState(output: output);
      case ToolExecutionFailure(:final code):
        state = state.copyWith(isRunning: false, errorCode: code);
    }
  }

  Future<void> deleteNote(String id) async {
    state = state.copyWith(isRunning: true, errorCode: null);
    final result = await ref
        .read(digitalNotesExecutorProvider)
        .execute(
          DigitalNotesInput(
            action: DigitalNoteAction.delete,
            id: id,
            query: _searchQuery,
            sortOrder: _sortOrder,
            filterMode: _filterMode,
            categoryFilter: _categoryFilter,
          ),
        );
    if (!ref.mounted) return;
    switch (result) {
      case ToolExecutionSuccess(:final output):
        state = ToolRunState(output: output);
      case ToolExecutionFailure(:final code):
        state = state.copyWith(isRunning: false, errorCode: code);
    }
  }

  Future<void> resolveConflictKeepLocal(String id) async {
    state = state.copyWith(isRunning: true, errorCode: null);
    final result = await ref
        .read(digitalNotesExecutorProvider)
        .execute(
          DigitalNotesInput(
            action: DigitalNoteAction.resolveKeepLocal,
            id: id,
            query: _searchQuery,
            sortOrder: _sortOrder,
            filterMode: _filterMode,
            categoryFilter: _categoryFilter,
          ),
        );
    if (!ref.mounted) return;
    switch (result) {
      case ToolExecutionSuccess(:final output):
        state = ToolRunState(output: output);
      case ToolExecutionFailure(:final code):
        state = state.copyWith(isRunning: false, errorCode: code);
    }
  }

  Future<void> resolveConflictUseServer(String id) async {
    state = state.copyWith(isRunning: true, errorCode: null);
    final result = await ref
        .read(digitalNotesExecutorProvider)
        .execute(
          DigitalNotesInput(
            action: DigitalNoteAction.resolveUseServer,
            id: id,
            query: _searchQuery,
            sortOrder: _sortOrder,
            filterMode: _filterMode,
            categoryFilter: _categoryFilter,
          ),
        );
    if (!ref.mounted) return;
    switch (result) {
      case ToolExecutionSuccess(:final output):
        state = ToolRunState(output: output);
      case ToolExecutionFailure(:final code):
        state = state.copyWith(isRunning: false, errorCode: code);
    }
  }

  void clearError() {
    if (state.errorCode == null) return;
    state = state.copyWith(errorCode: null);
  }
}

@riverpod
class ImageCompressController extends _$ImageCompressController {
  String? _lastOutputPath;

  @override
  ToolRunState<ImageCompressOutput> build() {
    final executor = ref.read(imageCompressExecutorProvider);
    ref.onDispose(() {
      final path = _lastOutputPath;
      _lastOutputPath = null;
      if (path != null) {
        executor.deleteTempOutput(path);
      }
    });
    return const ToolRunState<ImageCompressOutput>();
  }

  Future<void> compress({
    required String filePath,
    required String fileName,
    required int quality,
    int? maxWidth,
    ImageCompressionPreset preset = ImageCompressionPreset.custom,
    ImageOutputFormat outputFormat = ImageOutputFormat.keepOriginal,
    ImageResizeMode? resizeMode,
    int scalePercent = 100,
    int? targetWidth,
    int? targetHeight,
    bool maintainAspectRatio = true,
    int? targetSizeKb,
    bool stripMetadata = true,
    required String toolName,
  }) async {
    if (state.isRunning) return;
    final previousOutputPath = _lastOutputPath;
    state = state.copyWith(isRunning: true, errorCode: null);
    ref.read(imageExportControllerProvider.notifier).reset();

    final executor = ref.read(imageCompressExecutorProvider);
    final result = await executor.execute(
      ImageCompressInput(
        filePath: filePath,
        fileName: fileName,
        quality: quality,
        maxWidth: maxWidth,
        preset: preset,
        outputFormat: outputFormat,
        resizeMode: resizeMode,
        scalePercent: scalePercent,
        targetWidth: targetWidth,
        targetHeight: targetHeight,
        maintainAspectRatio: maintainAspectRatio,
        targetSizeKb: targetSizeKb,
        stripMetadata: stripMetadata,
      ),
    );
    if (!ref.mounted) return;

    if (previousOutputPath != null) {
      await executor.deleteTempOutput(previousOutputPath);
      _lastOutputPath = null;
    }

    switch (result) {
      case ToolExecutionSuccess(
        :final output,
        :final summary,
        :final durationMs,
      ):
        _lastOutputPath = output.outputFilePath;
        state = ToolRunState(output: output);
        await ref
            .read(historyControllerProvider.notifier)
            .recordSuccess(
              slug: ImageCompressExecutor.toolSlug,
              toolName: toolName,
              summary: summary,
              durationMs: durationMs,
            );
      case ToolExecutionFailure(:final code):
        state = ToolRunState(errorCode: code);
        await ref
            .read(historyControllerProvider.notifier)
            .recordFailure(
              slug: ImageCompressExecutor.toolSlug,
              toolName: toolName,
              errorCode: code,
            );
    }
  }

  Future<void> reset() async {
    final previousOutputPath = _lastOutputPath;
    _lastOutputPath = null;
    state = const ToolRunState<ImageCompressOutput>();
    ref.read(imageExportControllerProvider.notifier).reset();
    if (previousOutputPath != null) {
      await ref
          .read(imageCompressExecutorProvider)
          .deleteTempOutput(previousOutputPath);
    }
  }
}

/// Per-item input/output entry for batch image compression.
@immutable
class ImageBatchItemResult {
  const ImageBatchItemResult({
    required this.sourcePath,
    required this.sourceName,
    this.output,
    this.errorCode,
  });

  final String sourcePath;
  final String sourceName;
  final ImageCompressOutput? output;
  final ToolValidationCode? errorCode;

  bool get isSuccess => output != null && errorCode == null;
}

@freezed
abstract class ImageBatchState with _$ImageBatchState {
  const factory ImageBatchState({
    @Default(false) bool isRunning,
    @Default(false) bool isCancelled,
    @Default(0) int completedCount,
    @Default(0) int totalCount,
    @Default([]) List<ImageBatchItemResult> results,
  }) = _ImageBatchState;
}

@Riverpod(keepAlive: true)
class ImageBatchController extends _$ImageBatchController {
  final List<String> _tempPaths = [];
  bool _cancelRequested = false;

  @override
  ImageBatchState build() {
    final executor = ref.read(imageCompressExecutorProvider);
    ref.onDispose(() {
      for (final path in List<String>.from(_tempPaths)) {
        executor.deleteTempOutput(path);
      }
      _tempPaths.clear();
    });
    return const ImageBatchState();
  }

  Future<void> compressBatch({
    required List<ImageCompressInput> items,
    required String toolName,
  }) async {
    if (state.isRunning || items.isEmpty) return;

    final executor = ref.read(imageCompressExecutorProvider);
    await _cleanupTempFiles(executor);

    _cancelRequested = false;
    state = ImageBatchState(
      isRunning: true,
      completedCount: 0,
      totalCount: items.length,
    );

    final collected = <ImageBatchItemResult>[];
    var totalOriginal = 0;
    var totalCompressed = 0;
    var successCount = 0;

    for (var i = 0; i < items.length; i++) {
      if (_cancelRequested || !ref.mounted) {
        if (ref.mounted) {
          state = state.copyWith(isRunning: false, isCancelled: true);
        }
        return;
      }

      final item = items[i];
      final res = await executor.execute(item);
      if (!ref.mounted) return;

      switch (res) {
        case ToolExecutionSuccess(:final output):
          _tempPaths.add(output.outputFilePath);
          totalOriginal += output.originalBytes;
          totalCompressed += output.compressedBytes;
          successCount++;
          collected.add(
            ImageBatchItemResult(
              sourcePath: item.filePath,
              sourceName: item.fileName,
              output: output,
            ),
          );
        case ToolExecutionFailure(:final code):
          collected.add(
            ImageBatchItemResult(
              sourcePath: item.filePath,
              sourceName: item.fileName,
              errorCode: code,
            ),
          );
      }

      state = state.copyWith(
        completedCount: i + 1,
        results: List<ImageBatchItemResult>.unmodifiable(collected),
      );
    }

    if (!ref.mounted) return;
    state = state.copyWith(isRunning: false);

    if (successCount > 0) {
      final origKb = (totalOriginal / 1024).toStringAsFixed(0);
      final compKb = (totalCompressed / 1024).toStringAsFixed(0);
      await ref
          .read(historyControllerProvider.notifier)
          .recordSuccess(
            slug: ImageCompressExecutor.toolSlug,
            toolName: toolName,
            summary:
                'Batch $successCount/${items.length} • ${origKb}KB → ${compKb}KB',
          );
    }
  }

  void cancel() {
    if (!state.isRunning) return;
    _cancelRequested = true;
  }

  Future<void> reset() async {
    _cancelRequested = true;
    await _cleanupTempFiles(ref.read(imageCompressExecutorProvider));
    state = const ImageBatchState();
  }

  Future<void> _cleanupTempFiles(ImageCompressExecutor executor) async {
    for (final path in List<String>.from(_tempPaths)) {
      await executor.deleteTempOutput(path);
    }
    _tempPaths.clear();
  }
}

@freezed
abstract class ImageExportState with _$ImageExportState {
  const factory ImageExportState({
    @Default(false) bool isSaving,
    @Default(false) bool isSharing,
    String? savedFileName,
  }) = _ImageExportState;
}

@riverpod
class ImageExportController extends _$ImageExportController {
  @override
  ImageExportState build() => const ImageExportState();

  /// Saves the compressed image at [output] to device gallery once per tap.
  Future<ImageSaveResult?> saveToDevice(ImageCompressOutput output) async {
    if (state.isSaving) return null;
    state = state.copyWith(isSaving: true);
    try {
      final result = await ref
          .read(imageExportServiceProvider)
          .saveCompressedImage(
            filePath: output.outputFilePath,
            suggestedFileName: output.outputFileName,
          );
      if (!ref.mounted) return result;
      switch (result) {
        case ImageSaveSuccess(:final savedFileName):
          state = state.copyWith(isSaving: false, savedFileName: savedFileName);
        case ImageSaveFailure():
          state = state.copyWith(isSaving: false);
      }
      return result;
    } catch (error) {
      if (ref.mounted) {
        state = state.copyWith(isSaving: false);
      }
      return ImageSaveFailure(
        type: ImageSaveErrorType.saveFailed,
        detail: error.toString(),
      );
    }
  }

  /// Saves all successful compressed outputs in a batch, returning saved & failed counts.
  Future<({int saved, int failed})> saveBatchToDevice(
    List<ImageCompressOutput> outputs,
  ) async {
    if (state.isSaving || outputs.isEmpty) return (saved: 0, failed: 0);
    state = state.copyWith(isSaving: true);
    var saved = 0;
    var failed = 0;
    final service = ref.read(imageExportServiceProvider);
    for (final out in outputs) {
      final result = await service.saveCompressedImage(
        filePath: out.outputFilePath,
        suggestedFileName: out.outputFileName,
      );
      if (result is ImageSaveSuccess) {
        saved++;
      } else {
        failed++;
      }
    }
    if (ref.mounted) {
      state = state.copyWith(isSaving: false);
    }
    return (saved: saved, failed: failed);
  }

  /// Shares the actual compressed image file via the OS share sheet.
  Future<ImageShareResult?> shareCompressed(
    ImageCompressOutput output, {
    String? text,
  }) async {
    if (state.isSharing) return null;
    state = state.copyWith(isSharing: true);
    try {
      final result = await ref
          .read(imageExportServiceProvider)
          .shareCompressedImage(filePath: output.outputFilePath, text: text);
      if (ref.mounted) {
        state = state.copyWith(isSharing: false);
      }
      return result;
    } catch (error) {
      if (ref.mounted) {
        state = state.copyWith(isSharing: false);
      }
      return ImageShareFailure(detail: error.toString());
    }
  }

  void reset() {
    state = const ImageExportState();
  }
}

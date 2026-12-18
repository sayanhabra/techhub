import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:techhub_app/features/history/presentation/controllers/history_controller.dart';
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
class UpiQrController extends _$UpiQrController {
  @override
  ToolRunState<QrPayloadOutput> build() =>
      const ToolRunState<QrPayloadOutput>();

  Future<void> generate({
    required String payeeUpiId,
    required String payeeName,
    double? amount,
    String? note,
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

  String get searchQuery => _searchQuery;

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

  Future<void> loadNotes() async {
    final result = await ref
        .read(digitalNotesExecutorProvider)
        .execute(
          DigitalNotesInput(
            action: DigitalNoteAction.list,
            query: _searchQuery,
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

  Future<bool> saveNote({
    String? id,
    required String title,
    required String content,
    bool? isPinned,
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
            query: _searchQuery,
          ),
        );
    if (!ref.mounted) return false;
    switch (result) {
      case ToolExecutionSuccess(:final output, :final durationMs):
        state = ToolRunState(output: output);
        await ref
            .read(historyControllerProvider.notifier)
            .recordSuccess(
              slug: DigitalNotesExecutor.toolSlug,
              toolName: toolName,
              summary: 'Local note saved',
              durationMs: durationMs,
            );
        return true;
      case ToolExecutionFailure(:final code):
        state = state.copyWith(isRunning: false, errorCode: code);
        await ref
            .read(historyControllerProvider.notifier)
            .recordFailure(
              slug: DigitalNotesExecutor.toolSlug,
              toolName: toolName,
              errorCode: code,
            );
        return false;
    }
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
    required String toolName,
  }) async {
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

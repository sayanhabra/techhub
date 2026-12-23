import 'package:techhub_app/features/pdf_tools/core/enums/pdf_operation_type.dart';
import 'package:techhub_app/features/pdf_tools/core/models/pdf_document_model.dart';
import 'package:techhub_app/features/pdf_tools/core/models/pdf_operation_model.dart';
import 'package:techhub_app/features/pdf_tools/core/services/pdf_file_service.dart';
import 'package:techhub_app/features/pdf_tools/core/services/pdf_metadata_service.dart';
import 'package:techhub_app/features/pdf_tools/core/services/pdf_processing_service.dart';
import 'package:techhub_app/features/pdf_tools/core/services/pdf_validation_service.dart';

/// Domain repository contract coordinating file selection, validation,
/// metadata/document inspection, output naming, cleanup, and task execution.
abstract interface class PdfRepository {
  Future<List<PickedPdfFile>> pickPdfFiles({bool allowMultiple = false});

  Future<PdfValidationReport> validatePdf(String filePath);

  Future<PdfDocumentModel> inspectDocument(
    String filePath, {
    String? password,
    bool includePageDetails = false,
  });

  Future<PdfMetadata> extractMetadata(String filePath, {String? password});

  Future<int> getPageCount(String filePath, {String? password});

  Future<String> createOutputPath({
    required String sourceName,
    required PdfOperationType operation,
    String extension = 'pdf',
    bool temporary = false,
  });

  PdfOperationTask startOperation({
    required PdfOperationModel operation,
    required PdfOperationExecutor executor,
    bool validatePdfInputs = true,
  });

  void cancelOperation(String operationId);

  Future<void> cleanupFiles(Iterable<String> filePaths);

  Future<void> clearTempCache();
}

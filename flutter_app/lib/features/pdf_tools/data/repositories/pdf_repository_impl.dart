import 'package:techhub_app/features/pdf_tools/core/enums/pdf_operation_type.dart';
import 'package:techhub_app/features/pdf_tools/core/models/pdf_document_model.dart';
import 'package:techhub_app/features/pdf_tools/core/models/pdf_operation_model.dart';
import 'package:techhub_app/features/pdf_tools/core/services/pdf_file_service.dart';
import 'package:techhub_app/features/pdf_tools/core/services/pdf_metadata_service.dart';
import 'package:techhub_app/features/pdf_tools/core/services/pdf_processing_service.dart';
import 'package:techhub_app/features/pdf_tools/core/services/pdf_validation_service.dart';
import 'package:techhub_app/features/pdf_tools/domain/repositories/pdf_repository.dart';

/// Concrete implementation of [PdfRepository] delegating across dedicated services.
class PdfRepositoryImpl implements PdfRepository {
  const PdfRepositoryImpl({
    required this._fileService,
    required this._validationService,
    required this._metadataService,
    required this._processingService,
  });

  final PdfFileService _fileService;
  final PdfValidationService _validationService;
  final PdfMetadataService _metadataService;
  final PdfProcessingService _processingService;

  @override
  Future<List<PickedPdfFile>> pickPdfFiles({bool allowMultiple = false}) {
    return _fileService.pickPdfFiles(allowMultiple: allowMultiple);
  }

  @override
  Future<PdfValidationReport> validatePdf(String filePath) {
    return _validationService.validateFile(filePath);
  }

  @override
  Future<PdfDocumentModel> inspectDocument(
    String filePath, {
    String? password,
    bool includePageDetails = false,
  }) {
    return _metadataService.inspectDocument(
      filePath,
      password: password,
      includePageDetails: includePageDetails,
    );
  }

  @override
  Future<PdfMetadata> extractMetadata(String filePath, {String? password}) {
    return _metadataService.extractMetadata(filePath, password: password);
  }

  @override
  Future<int> getPageCount(String filePath, {String? password}) {
    return _metadataService.getPageCount(filePath, password: password);
  }

  @override
  Future<String> createOutputPath({
    required String sourceName,
    required PdfOperationType operation,
    String extension = 'pdf',
    bool temporary = false,
  }) {
    return _fileService.createUniqueOutputPath(
      sourceName: sourceName,
      operation: operation,
      extension: extension,
      temporary: temporary,
    );
  }

  @override
  PdfOperationTask startOperation({
    required PdfOperationModel operation,
    required PdfOperationExecutor executor,
    bool validatePdfInputs = true,
  }) {
    return _processingService.startOperation(
      operation: operation,
      executor: executor,
      validatePdfInputs: validatePdfInputs,
    );
  }

  @override
  void cancelOperation(String operationId) {
    _processingService.cancelOperation(operationId);
  }

  @override
  Future<void> cleanupFiles(Iterable<String> filePaths) {
    return _fileService.deleteFiles(filePaths);
  }

  @override
  Future<void> clearTempCache() {
    return _fileService.clearWorkingTempCache();
  }
}

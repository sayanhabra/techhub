import 'package:flutter/foundation.dart';
import 'package:pdfrx/pdfrx.dart';
import 'package:techhub_app/features/pdf_tools/core/exceptions/pdf_processing_exception.dart';
import 'package:techhub_app/features/pdf_tools/core/models/pdf_document_model.dart';
import 'package:techhub_app/features/pdf_tools/core/models/pdf_page_model.dart';
import 'package:techhub_app/features/pdf_tools/core/services/pdf_validation_service.dart';

/// Typed document metadata retrieved from a validated PDF file.
@immutable
class PdfMetadata {
  const PdfMetadata({
    required this.pageCount,
    this.pdfVersion,
    this.isEncrypted = false,
    this.title,
    this.author,
    this.subject,
    this.creator,
    this.producer,
    this.creationDate,
    this.modificationDate,
  });

  final int pageCount;
  final String? pdfVersion;
  final bool isEncrypted;
  final String? title;
  final String? author;
  final String? subject;
  final String? creator;
  final String? producer;
  final DateTime? creationDate;
  final DateTime? modificationDate;
}

typedef PdfDocumentOpener =
    Future<PdfDocument> Function(
      String filePath, {
      String? password,
      bool useProgressiveLoading,
    });

/// Extracts PDF metadata, page counts, and page geometry without loading full bitmaps.
abstract interface class PdfMetadataService {
  Future<PdfMetadata> extractMetadata(String filePath, {String? password});

  Future<PdfDocumentModel> inspectDocument(
    String filePath, {
    String? password,
    bool includePageDetails = false,
  });

  Future<int> getPageCount(String filePath, {String? password});
}

class DefaultPdfMetadataService implements PdfMetadataService {
  DefaultPdfMetadataService({
    required this._validationService,
    PdfDocumentOpener? documentOpener,
    Future<void> Function()? initializer,
  }) : _documentOpener = documentOpener ?? _defaultOpenDocument,
       _initializer = initializer ?? _defaultInit;

  final PdfValidationService _validationService;
  final PdfDocumentOpener _documentOpener;
  final Future<void> Function() _initializer;

  static Future<void> _defaultInit() => pdfrxFlutterInitialize();

  static Future<PdfDocument> _defaultOpenDocument(
    String filePath, {
    String? password,
    bool useProgressiveLoading = false,
  }) {
    return PdfDocument.openFile(
      filePath,
      passwordProvider: password == null
          ? null
          : createSimplePasswordProvider(password),
      firstAttemptByEmptyPassword: password == null,
      useProgressiveLoading: useProgressiveLoading,
    );
  }

  @override
  Future<PdfMetadata> extractMetadata(
    String filePath, {
    String? password,
  }) async {
    final docModel = await inspectDocument(
      filePath,
      password: password,
      includePageDetails: false,
    );
    return PdfMetadata(
      pageCount: docModel.pageCount,
      pdfVersion: docModel.pdfVersion,
      isEncrypted: docModel.isEncrypted,
      title: docModel.title,
      author: docModel.author,
      subject: docModel.subject,
      creator: docModel.creator,
      producer: docModel.producer,
      creationDate: docModel.createdAt,
      modificationDate: docModel.modifiedAt,
    );
  }

  @override
  Future<int> getPageCount(String filePath, {String? password}) async {
    final docModel = await inspectDocument(
      filePath,
      password: password,
      includePageDetails: false,
    );
    return docModel.pageCount;
  }

  @override
  Future<PdfDocumentModel> inspectDocument(
    String filePath, {
    String? password,
    bool includePageDetails = false,
  }) async {
    final report = await _validationService.validateFile(filePath);
    final hasPassword = password != null && password.isNotEmpty;
    PdfDocument? document;

    try {
      await _initializer();
      document = await _documentOpener(
        report.filePath,
        password: password,
        useProgressiveLoading: !includePageDetails,
      );

      final pageModels = includePageDetails
          ? document.pages
                .map(
                  (page) => PdfPageModel(
                    pageIndex: page.pageNumber - 1,
                    pageNumber: page.pageNumber,
                    width: page.width,
                    height: page.height,
                    rotation: _rotationToDegrees(page.rotation),
                  ),
                )
                .toList(growable: false)
          : const <PdfPageModel>[];

      return PdfDocumentModel(
        filePath: report.filePath,
        fileName: report.fileName,
        fileSizeBytes: report.fileSizeBytes,
        pageCount: document.pages.length,
        createdAt: report.probe.creationDate,
        modifiedAt: report.probe.modificationDate,
        fileExtension: 'pdf',
        mimeType: 'application/pdf',
        pdfVersion: report.probe.pdfVersion,
        isEncrypted: document.isEncrypted || report.probe.isEncrypted,
        title: report.probe.title,
        author: report.probe.author,
        subject: report.probe.subject,
        creator: report.probe.creator,
        producer: report.probe.producer,
        pages: pageModels,
      );
    } catch (error, stackTrace) {
      throw PdfProcessingException.fromError(
        error,
        stackTrace: stackTrace,
        hasSuppliedPassword: hasPassword,
      );
    } finally {
      await document?.dispose();
    }
  }

  static int _rotationToDegrees(PdfPageRotation rotation) {
    return switch (rotation) {
      PdfPageRotation.none => 0,
      PdfPageRotation.clockwise90 => 90,
      PdfPageRotation.clockwise180 => 180,
      PdfPageRotation.clockwise270 => 270,
    };
  }
}

import 'package:flutter/foundation.dart';
import 'package:techhub_app/features/pdf_tools/core/models/pdf_page_model.dart';

/// Immutable representation of an inspected PDF file and its document metadata.
@immutable
class PdfDocumentModel {
  const PdfDocumentModel({
    required this.filePath,
    required this.fileName,
    required this.fileSizeBytes,
    required this.pageCount,
    this.createdAt,
    this.modifiedAt,
    this.fileExtension = 'pdf',
    this.mimeType = 'application/pdf',
    this.pdfVersion,
    this.isEncrypted = false,
    this.title,
    this.author,
    this.subject,
    this.creator,
    this.producer,
    this.pages = const [],
  });

  final String filePath;
  final String fileName;
  final int fileSizeBytes;
  final int pageCount;
  final DateTime? createdAt;
  final DateTime? modifiedAt;
  final String fileExtension;
  final String mimeType;
  final String? pdfVersion;
  final bool isEncrypted;
  final String? title;
  final String? author;
  final String? subject;
  final String? creator;
  final String? producer;
  final List<PdfPageModel> pages;

  PdfDocumentModel copyWith({
    String? filePath,
    String? fileName,
    int? fileSizeBytes,
    int? pageCount,
    DateTime? createdAt,
    DateTime? modifiedAt,
    String? fileExtension,
    String? mimeType,
    String? pdfVersion,
    bool? isEncrypted,
    String? title,
    String? author,
    String? subject,
    String? creator,
    String? producer,
    List<PdfPageModel>? pages,
  }) {
    return PdfDocumentModel(
      filePath: filePath ?? this.filePath,
      fileName: fileName ?? this.fileName,
      fileSizeBytes: fileSizeBytes ?? this.fileSizeBytes,
      pageCount: pageCount ?? this.pageCount,
      createdAt: createdAt ?? this.createdAt,
      modifiedAt: modifiedAt ?? this.modifiedAt,
      fileExtension: fileExtension ?? this.fileExtension,
      mimeType: mimeType ?? this.mimeType,
      pdfVersion: pdfVersion ?? this.pdfVersion,
      isEncrypted: isEncrypted ?? this.isEncrypted,
      title: title ?? this.title,
      author: author ?? this.author,
      subject: subject ?? this.subject,
      creator: creator ?? this.creator,
      producer: producer ?? this.producer,
      pages: pages ?? this.pages,
    );
  }

  Map<String, dynamic> toJson() => {
    'file_path': filePath,
    'file_name': fileName,
    'file_size_bytes': fileSizeBytes,
    'page_count': pageCount,
    if (createdAt != null) 'created_at': createdAt!.toUtc().toIso8601String(),
    if (modifiedAt != null)
      'modified_at': modifiedAt!.toUtc().toIso8601String(),
    'file_extension': fileExtension,
    'mime_type': mimeType,
    if (pdfVersion != null) 'pdf_version': pdfVersion,
    'is_encrypted': isEncrypted,
    if (title != null) 'title': title,
    if (author != null) 'author': author,
    if (subject != null) 'subject': subject,
    if (creator != null) 'creator': creator,
    if (producer != null) 'producer': producer,
    'pages': pages.map((p) => p.toJson()).toList(growable: false),
  };

  factory PdfDocumentModel.fromJson(Map<String, dynamic> json) {
    final rawPages = json['pages'];
    return PdfDocumentModel(
      filePath: json['file_path'] as String? ?? '',
      fileName: json['file_name'] as String? ?? '',
      fileSizeBytes: (json['file_size_bytes'] as num?)?.toInt() ?? 0,
      pageCount: (json['page_count'] as num?)?.toInt() ?? 0,
      createdAt: DateTime.tryParse(json['created_at'] as String? ?? ''),
      modifiedAt: DateTime.tryParse(json['modified_at'] as String? ?? ''),
      fileExtension: json['file_extension'] as String? ?? 'pdf',
      mimeType: json['mime_type'] as String? ?? 'application/pdf',
      pdfVersion: json['pdf_version'] as String?,
      isEncrypted: json['is_encrypted'] as bool? ?? false,
      title: json['title'] as String?,
      author: json['author'] as String?,
      subject: json['subject'] as String?,
      creator: json['creator'] as String?,
      producer: json['producer'] as String?,
      pages: rawPages is List
          ? rawPages
                .whereType<Map>()
                .map(
                  (item) =>
                      PdfPageModel.fromJson(Map<String, dynamic>.from(item)),
                )
                .toList(growable: false)
          : const [],
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PdfDocumentModel &&
          filePath == other.filePath &&
          fileName == other.fileName &&
          fileSizeBytes == other.fileSizeBytes &&
          pageCount == other.pageCount &&
          createdAt == other.createdAt &&
          modifiedAt == other.modifiedAt &&
          fileExtension == other.fileExtension &&
          mimeType == other.mimeType &&
          pdfVersion == other.pdfVersion &&
          isEncrypted == other.isEncrypted &&
          title == other.title &&
          author == other.author &&
          subject == other.subject &&
          creator == other.creator &&
          producer == other.producer &&
          listEquals(pages, other.pages);

  @override
  int get hashCode => Object.hash(
    filePath,
    fileName,
    fileSizeBytes,
    pageCount,
    createdAt,
    modifiedAt,
    fileExtension,
    mimeType,
    pdfVersion,
    isEncrypted,
    title,
    author,
    subject,
    creator,
    producer,
    Object.hashAll(pages),
  );
}

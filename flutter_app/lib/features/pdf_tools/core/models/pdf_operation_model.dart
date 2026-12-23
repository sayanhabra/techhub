import 'package:flutter/foundation.dart';
import 'package:techhub_app/features/pdf_tools/core/enums/pdf_operation_type.dart';

/// Immutable descriptor encapsulating inputs and options for a PDF operation.
@immutable
class PdfOperationModel {
  const PdfOperationModel({
    required this.operationId,
    required this.type,
    required this.inputPaths,
    this.outputFileNameHint,
    this.options = const {},
    this.createdAt,
  });

  final String operationId;
  final PdfOperationType type;
  final List<String> inputPaths;
  final String? outputFileNameHint;
  final Map<String, dynamic> options;
  final DateTime? createdAt;

  PdfOperationModel copyWith({
    String? operationId,
    PdfOperationType? type,
    List<String>? inputPaths,
    String? outputFileNameHint,
    Map<String, dynamic>? options,
    DateTime? createdAt,
  }) {
    return PdfOperationModel(
      operationId: operationId ?? this.operationId,
      type: type ?? this.type,
      inputPaths: inputPaths ?? this.inputPaths,
      outputFileNameHint: outputFileNameHint ?? this.outputFileNameHint,
      options: options ?? this.options,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
    'operation_id': operationId,
    'type': type.name,
    'input_paths': inputPaths,
    if (outputFileNameHint != null) 'output_file_name_hint': outputFileNameHint,
    'options': options,
    if (createdAt != null) 'created_at': createdAt!.toUtc().toIso8601String(),
  };

  factory PdfOperationModel.fromJson(Map<String, dynamic> json) {
    final typeName = json['type'] as String? ?? '';
    final parsedType = PdfOperationType.values.firstWhere(
      (e) => e.name == typeName,
      orElse: () => PdfOperationType.inspectDocumentInfo,
    );
    final rawPaths = json['input_paths'];
    final rawOptions = json['options'];
    return PdfOperationModel(
      operationId: json['operation_id'] as String? ?? '',
      type: parsedType,
      inputPaths: rawPaths is List
          ? rawPaths.whereType<String>().toList(growable: false)
          : const [],
      outputFileNameHint: json['output_file_name_hint'] as String?,
      options: rawOptions is Map
          ? Map<String, dynamic>.from(rawOptions)
          : const {},
      createdAt: DateTime.tryParse(json['created_at'] as String? ?? ''),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PdfOperationModel &&
          operationId == other.operationId &&
          type == other.type &&
          listEquals(inputPaths, other.inputPaths) &&
          outputFileNameHint == other.outputFileNameHint &&
          mapEquals(options, other.options) &&
          createdAt == other.createdAt;

  @override
  int get hashCode => Object.hash(
    operationId,
    type,
    Object.hashAll(inputPaths),
    outputFileNameHint,
    Object.hashAll(options.entries.map((e) => Object.hash(e.key, e.value))),
    createdAt,
  );
}

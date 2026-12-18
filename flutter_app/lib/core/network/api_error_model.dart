import 'package:freezed_annotation/freezed_annotation.dart';

part 'api_error_model.freezed.dart';
part 'api_error_model.g.dart';

/// Inner error object matching the FastAPI error envelope (`backend/API_CONTRACT.md`).
@freezed
abstract class ApiErrorDetail with _$ApiErrorDetail {
  const factory ApiErrorDetail({
    required String code,
    required String message,
    dynamic details,
    @JsonKey(name: 'request_id') String? requestId,
  }) = _ApiErrorDetail;

  factory ApiErrorDetail.fromJson(Map<String, dynamic> json) =>
      _$ApiErrorDetailFromJson(json);
}

/// Top-level FastAPI error payload `{"error": {...}}`.
@freezed
abstract class ApiErrorEnvelope with _$ApiErrorEnvelope {
  const factory ApiErrorEnvelope({required ApiErrorDetail error}) =
      _ApiErrorEnvelope;

  factory ApiErrorEnvelope.fromJson(Map<String, dynamic> json) =>
      _$ApiErrorEnvelopeFromJson(json);
}

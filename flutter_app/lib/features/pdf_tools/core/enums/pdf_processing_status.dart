/// Lifecycle state of a PDF processing operation.
enum PdfProcessingStatus {
  idle,
  validating,
  processing,
  completed,
  cancelled,
  failed;

  bool get isTerminal =>
      this == completed || this == cancelled || this == failed;

  bool get isActive => this == validating || this == processing;
}

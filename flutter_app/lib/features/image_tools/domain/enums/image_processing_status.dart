/// Shared lifecycle status for all image tool operations.
enum ImageProcessingStatus {
  idle,
  selecting,
  validating,
  ready,
  processing,
  cancelling,
  completed,
  partiallyCompleted,
  failed;

  bool get isActive =>
      this == selecting ||
      this == validating ||
      this == processing ||
      this == cancelling;

  bool get isBusy =>
      this == selecting ||
      this == validating ||
      this == processing ||
      this == cancelling;

  bool get isTerminal =>
      this == completed || this == partiallyCompleted || this == failed;

  bool get isSuccess => this == completed || this == partiallyCompleted;

  bool get canCancel => this == validating || this == processing;

  String get displayLabel => switch (this) {
    idle => 'Idle',
    selecting => 'Selecting images',
    validating => 'Validating images',
    ready => 'Ready',
    processing => 'Processing',
    cancelling => 'Cancelling',
    completed => 'Completed',
    partiallyCompleted => 'Partially completed',
    failed => 'Failed',
  };
}

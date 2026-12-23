/// Classification of a catalog tool's runtime capability in Phase 7.
enum ToolCapabilityKind { local, backend, hybrid, unsupported }

/// Typed validation and execution failure codes mapped to localized messages.
enum ToolValidationCode {
  emptyInput,
  invalidAmount,
  invalidTaxRate,
  invalidUpiId,
  invalidPayeeName,
  invalidTransactionNote,
  invalidTransactionRef,
  invalidWifiSsid,
  missingWifiPassword,
  weakWifiPassword,
  invalidNoteInput,
  missingFile,
  invalidFileType,
  fileTooLarge,
  invalidQuality,
  invalidDimensions,
  invalidTargetSize,
  unreadableImage,
  backendOnlyTool,
  unsupportedTool,
  executionFailed,
}

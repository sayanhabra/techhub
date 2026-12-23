/// Supported PDF splitting strategies in Phase 10.5.
enum SplitPdfMode {
  everyPage('Every Page', 'Create one PDF file per page'),
  customRanges('Custom Ranges', 'Split into custom page ranges (e.g. 1-5)'),
  fixedPageCount('Fixed Count', 'Split into equal groups of N pages'),
  extractSelected('Extract Pages', 'Combine selected pages into one PDF');

  const SplitPdfMode(this.label, this.description);

  final String label;
  final String description;
}

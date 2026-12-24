/// Resize sizing mode supported by the Phase 11.3 Image Resizer.
enum ImageResizeToolMode {
  customDimensions('Custom px'),
  percentage('Percentage'),
  preset('Presets');

  const ImageResizeToolMode(this.label);

  final String label;
}

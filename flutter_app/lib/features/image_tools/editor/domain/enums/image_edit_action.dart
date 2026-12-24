/// Edit action types tracked in the non-destructive undo/redo history stack.
enum ImageEditAction {
  adjust('Adjustment'),
  filter('Filter'),
  crop('Crop'),
  rotate('Rotate'),
  flip('Flip'),
  reset('Reset');

  const ImageEditAction(this.label);

  final String label;
}

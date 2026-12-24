/// Common reference dimension presets for the Phase 11.3 Image Resizer.
///
/// Dimensions are documented reference sizes only — social platforms and
/// devices may change recommended specifications over time.
enum ImageResizePreset {
  whatsappProfile(
    label: 'WhatsApp profile',
    subtitle: 'Common square avatar reference',
    width: 640,
    height: 640,
  ),
  instagramSquare(
    label: 'Instagram square post',
    subtitle: '1:1 feed reference',
    width: 1080,
    height: 1080,
  ),
  instagramPortrait(
    label: 'Instagram portrait post',
    subtitle: '4:5 feed reference',
    width: 1080,
    height: 1350,
  ),
  instagramStory(
    label: 'Instagram story',
    subtitle: '9:16 vertical reference',
    width: 1080,
    height: 1920,
  ),
  facebookPost(
    label: 'Facebook post',
    subtitle: 'Landscape link/feed reference',
    width: 1200,
    height: 630,
  ),
  youtubeThumbnail(
    label: 'YouTube thumbnail',
    subtitle: '16:9 thumbnail reference',
    width: 1280,
    height: 720,
  ),
  hdWallpaper(
    label: 'HD wallpaper',
    subtitle: '720p widescreen reference',
    width: 1280,
    height: 720,
  ),
  fullHdWallpaper(
    label: 'Full HD wallpaper',
    subtitle: '1080p widescreen reference',
    width: 1920,
    height: 1080,
  ),
  custom(
    label: 'Custom dimensions',
    subtitle: 'Enter exact width and height',
    width: null,
    height: null,
  );

  const ImageResizePreset({
    required this.label,
    required this.subtitle,
    required this.width,
    required this.height,
  });

  final String label;
  final String subtitle;
  final int? width;
  final int? height;

  bool get hasFixedDimensions => width != null && height != null;

  String get dimensionLabel =>
      hasFixedDimensions ? '$width × $height px' : 'Custom';
}

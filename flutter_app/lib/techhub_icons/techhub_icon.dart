import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Tintable UI icon. Works with every `AppIcons.*` constant (outline, Filled, Disabled).
class TechHubIcon extends StatelessWidget {
  const TechHubIcon(
    this.asset, {
    super.key,
    this.size = 24,
    this.color,
    this.semanticLabel,
  });
  final String asset;
  final double size;
  final Color? color;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final c =
        color ??
        IconTheme.of(context).color ??
        Theme.of(context).colorScheme.onSurface;
    return SvgPicture.asset(
      asset,
      width: size,
      height: size,
      semanticsLabel: semanticLabel,
      colorFilter: ColorFilter.mode(c, BlendMode.srcIn),
    );
  }
}

/// Full-colour illustration (category tiles, features, premium). Never tint these.
class TechHubIllustration extends StatelessWidget {
  const TechHubIllustration(this.asset, {super.key, this.size = 64});
  final String asset;
  final double size;

  @override
  Widget build(BuildContext context) =>
      SvgPicture.asset(asset, width: size, height: size);
}

/// Theme-aware TechHub+ isometric geometric brand mark rendered from official SVG assets.
class TechHubBrandMark extends StatelessWidget {
  const TechHubBrandMark({super.key, this.size = 32});

  final double size;

  static const String lightAsset = 'assets/branding/logo/techhub_logo_mark.svg';
  static const String darkAsset =
      'assets/branding/logo/techhub_logo_mark_dark.svg';

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return SvgPicture.asset(
      isDark ? darkAsset : lightAsset,
      width: size,
      height: size,
    );
  }
}

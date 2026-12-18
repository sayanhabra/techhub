import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Typographic scale using Inter for Latin UI, Noto Sans Bengali for Bengali,
/// and Noto Sans Devanagari for Hindi.
abstract final class AppTypography {
  static TextTheme buildTextTheme({
    required Brightness brightness,
    required Locale locale,
    required Color primaryTextColor,
    required Color secondaryTextColor,
  }) {
    final baseTheme = brightness == Brightness.dark
        ? ThemeData.dark(useMaterial3: true).textTheme
        : ThemeData.light(useMaterial3: true).textTheme;

    final fontTheme = switch (locale.languageCode) {
      'bn' => GoogleFonts.notoSansBengaliTextTheme(baseTheme),
      'hi' => GoogleFonts.notoSansDevanagariTextTheme(baseTheme),
      _ => GoogleFonts.interTextTheme(baseTheme),
    };

    return fontTheme.copyWith(
      // Display typography
      displaySmall: fontTheme.displaySmall?.copyWith(
        fontSize: 32,
        fontWeight: FontWeight.w700,
        height: 1.2,
        letterSpacing: -0.5,
        color: primaryTextColor,
      ),
      // Heading typography
      headlineSmall: fontTheme.headlineSmall?.copyWith(
        fontSize: 24,
        fontWeight: FontWeight.w700,
        height: 1.25,
        letterSpacing: -0.25,
        color: primaryTextColor,
      ),
      titleLarge: fontTheme.titleLarge?.copyWith(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        height: 1.3,
        color: primaryTextColor,
      ),
      titleMedium: fontTheme.titleMedium?.copyWith(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        height: 1.35,
        color: primaryTextColor,
      ),
      // Body typography
      bodyLarge: fontTheme.bodyLarge?.copyWith(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        height: 1.5,
        color: primaryTextColor,
      ),
      bodyMedium: fontTheme.bodyMedium?.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        height: 1.45,
        color: secondaryTextColor,
      ),
      // Caption typography
      bodySmall: fontTheme.bodySmall?.copyWith(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        height: 1.35,
        color: secondaryTextColor,
      ),
      labelSmall: fontTheme.labelSmall?.copyWith(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        height: 1.3,
        letterSpacing: 0.2,
        color: secondaryTextColor,
      ),
      // Button typography
      labelLarge: fontTheme.labelLarge?.copyWith(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        height: 1.2,
        letterSpacing: 0.1,
      ),
    );
  }
}

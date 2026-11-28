import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Type scale (STEP 5B-B).
/// Headings: Plus Jakarta Sans 600-700, line height 1.2.
/// Body: Inter 400-500, line height 1.5.
///
///   displayLarge   56 (mobile 36)  hero name
///   headlineLarge  40 (mobile 30)  h1
///   headlineMedium 32 (mobile 26)  h2 / section titles
///   headlineSmall  24 (mobile 22)  h3
///   titleMedium    18              card titles
///   bodyLarge      18              lead paragraph
///   bodyMedium     16              default body text
///   bodySmall      14              captions, dates (secondary color)
///   labelLarge     15              buttons
abstract final class AppTypography {
  /// Set false in widget tests (no network to download fonts).
  static bool useGoogleFonts = true;

  static TextTheme textTheme({
    required Color primary,
    required Color secondary,
  }) {
    TextStyle heading(double size, FontWeight weight) {
      final s = TextStyle(
        fontSize: size,
        fontWeight: weight,
        height: 1.2,
        letterSpacing: size >= 32 ? -0.5 : 0,
        color: primary,
      );
      return useGoogleFonts ? GoogleFonts.plusJakartaSans(textStyle: s) : s;
    }

    TextStyle body(
      double size, {
      FontWeight weight = FontWeight.w400,
      Color? color,
    }) {
      final s = TextStyle(
        fontSize: size,
        fontWeight: weight,
        height: 1.5,
        color: color ?? primary,
      );
      return useGoogleFonts ? GoogleFonts.inter(textStyle: s) : s;
    }

    return TextTheme(
      displayLarge: heading(56, FontWeight.w700),
      displayMedium: heading(48, FontWeight.w700),
      displaySmall: heading(44, FontWeight.w700),
      headlineLarge: heading(40, FontWeight.w700),
      headlineMedium: heading(32, FontWeight.w700),
      headlineSmall: heading(24, FontWeight.w600),
      titleLarge: heading(20, FontWeight.w600),
      titleMedium: heading(18, FontWeight.w600),
      titleSmall: heading(16, FontWeight.w600),
      bodyLarge: body(18),
      bodyMedium: body(16),
      bodySmall: body(14, color: secondary),
      labelLarge: body(15, weight: FontWeight.w600),
      labelMedium: body(14, weight: FontWeight.w500),
      labelSmall: body(12, weight: FontWeight.w500, color: secondary),
    );
  }

  /// Smaller headings for phones (width < Breakpoints.mobile).
  static TextTheme mobile(TextTheme t) => t.copyWith(
    displayLarge: t.displayLarge?.copyWith(fontSize: 36),
    displayMedium: t.displayMedium?.copyWith(fontSize: 34),
    displaySmall: t.displaySmall?.copyWith(fontSize: 32),
    headlineLarge: t.headlineLarge?.copyWith(fontSize: 30),
    headlineMedium: t.headlineMedium?.copyWith(fontSize: 26),
    headlineSmall: t.headlineSmall?.copyWith(fontSize: 22),
    bodyLarge: t.bodyLarge?.copyWith(fontSize: 17),
  );
}

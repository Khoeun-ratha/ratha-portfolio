import 'package:flutter/material.dart';

/// Spacing steps (STEP 5B-C): 4, 8, 12, 16, 24, 32, 48, 64, 96.
abstract final class AppSpacing {
  static const xxs = 4.0;
  static const xs = 8.0;
  static const sm = 12.0;
  static const md = 16.0;
  static const lg = 24.0;
  static const xl = 32.0;
  static const xxl = 48.0;
  static const xxxl = 64.0;
  static const huge = 96.0;

  /// Vertical padding of each page section.
  static const sectionDesktop = huge;
  static const sectionMobile = xxxl;

  /// Side padding of page content.
  static const gutterDesktop = xl;
  static const gutterMobile = md;

  /// Max width of page content, centered.
  static const maxContentWidth = 1200.0;
}

abstract final class AppRadius {
  static const card = 12.0;
  static const pill = 999.0;

  static final cardBorder = BorderRadius.circular(card);
  static final pillBorder = BorderRadius.circular(pill);
}

/// Layout breakpoints (STEP 6).
abstract final class Breakpoints {
  /// width < mobile -> 1 column, hamburger menu
  static const mobile = 600.0;

  /// mobile <= width < tablet -> 2 columns; above -> 3 columns
  static const tablet = 1024.0;
}

/// Motion rules (STEP 5B-E).
abstract final class AppMotion {
  static const hover = Duration(milliseconds: 180);
  static const entrance = Duration(milliseconds: 500);
  static const themeSwitch = Duration(milliseconds: 300);
  static const max = Duration(milliseconds: 800);

  /// Delay added per item in a staggered list.
  static const staggerMs = 80;

  static const entranceCurve = Curves.easeOutCubic;
  static const hoverCurve = Curves.easeInOut;

  /// Scale for hovered cards.
  static const hoverScale = 1.03;
}

abstract final class AppShadows {
  /// Soft shadow in light mode; none in dark mode (use a border instead).
  static List<BoxShadow> card(Brightness brightness) =>
      brightness == Brightness.dark
          ? const []
          : const [
              BoxShadow(
                color: Color(0x0F0F172A), // textPrimary @ 6%
                blurRadius: 24,
                offset: Offset(0, 8),
              ),
            ];

  /// Stronger lift for hovered cards in light mode.
  static List<BoxShadow> cardHover(Brightness brightness) =>
      brightness == Brightness.dark
          ? const []
          : const [
              BoxShadow(
                color: Color(0x1A0F172A), // 10%
                blurRadius: 32,
                offset: Offset(0, 16),
              ),
            ];
}

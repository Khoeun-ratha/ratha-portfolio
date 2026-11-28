import 'package:flutter/material.dart';

/// Raw palette (STEP 5B-A, "aurora" refresh). Widgets should NOT use these
/// directly; read colors from the theme: `context.palette.primary` or
/// `Theme.of(context).colorScheme`.
///
/// Brand: blue (matches the CV) -> violet -> cyan aurora gradient.
/// Every text color is >= 4.5:1 on its background (checked).
abstract final class AppColors {
  // ---- Light mode ----
  static const backgroundLight = Color(0xFFFFFFFF);
  static const surfaceLight = Color(0xFFF7F9FD);
  static const surfaceVariantLight = Color(0xFFEEF2FA);
  static const borderLight = Color(0xFFE2E8F0);
  static const textPrimaryLight = Color(0xFF0B1220);
  static const textSecondaryLight = Color(0xFF475569);
  static const primaryLight = Color(0xFF1D4ED8); // blue-700, 6.7:1 on white
  static const onPrimaryLight = Color(0xFFFFFFFF);
  static const accentLight = Color(0xFF7C3AED); // violet-600
  static const accent2Light = Color(0xFF0891B2); // cyan-600
  static const ctaStartLight = Color(0xFF1D4ED8);
  static const ctaEndLight = Color(0xFF7C3AED);
  // #16A34A was only 3.3:1 on white; #15803D passes 4.5:1.
  static const successLight = Color(0xFF15803D);
  static const errorLight = Color(0xFFDC2626);

  // ---- Dark mode ----
  static const backgroundDark = Color(0xFF060912);
  static const surfaceDark = Color(0xFF0D1322);
  static const surfaceVariantDark = Color(0xFF161E31);
  static const borderDark = Color(0xFF1F2A40);
  static const textPrimaryDark = Color(0xFFE8EDF7);
  static const textSecondaryDark = Color(0xFF94A3B8);
  static const primaryDark = Color(0xFF60A5FA);
  static const onPrimaryDark = Color(0xFF060912);
  static const accentDark = Color(0xFFA78BFA); // violet-400
  static const accent2Dark = Color(0xFF22D3EE); // cyan-400
  static const ctaStartDark = Color(0xFF2563EB); // white text 5.2:1
  static const ctaEndDark = Color(0xFF7C3AED);
  static const successDark = Color(0xFF4ADE80);
  static const errorDark = Color(0xFFF87171);
}

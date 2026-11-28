import 'package:flutter/material.dart';

/// Raw palette (STEP 5B-A). Widgets should NOT use these directly;
/// read colors from the theme: `context.palette.primary` or
/// `Theme.of(context).colorScheme`.
abstract final class AppColors {
  // ---- Light mode ----
  static const backgroundLight = Color(0xFFFFFFFF);
  static const surfaceLight = Color(0xFFF8FAFC);
  static const surfaceVariantLight = Color(0xFFF1F5F9);
  static const borderLight = Color(0xFFE2E8F0);
  static const textPrimaryLight = Color(0xFF0F172A);
  static const textSecondaryLight = Color(0xFF475569);
  static const primaryLight = Color(0xFF1E40AF); // navy, matches the CV
  static const onPrimaryLight = Color(0xFFFFFFFF);
  static const accentLight = Color(0xFF0284C7);
  // #16A34A was only 3.3:1 on white; #15803D passes 4.5:1.
  static const successLight = Color(0xFF15803D);
  static const errorLight = Color(0xFFDC2626);

  // ---- Dark mode ----
  static const backgroundDark = Color(0xFF0B1120);
  static const surfaceDark = Color(0xFF111827);
  static const surfaceVariantDark = Color(0xFF1E293B);
  static const borderDark = Color(0xFF1E293B);
  static const textPrimaryDark = Color(0xFFF1F5F9);
  static const textSecondaryDark = Color(0xFF94A3B8);
  static const primaryDark = Color(0xFF60A5FA);
  static const onPrimaryDark = Color(0xFF0B1120);
  static const accentDark = Color(0xFF38BDF8);
  static const successDark = Color(0xFF4ADE80);
  static const errorDark = Color(0xFFF87171);
}

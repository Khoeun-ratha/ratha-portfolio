import 'package:flutter/material.dart';

import 'app_colors.dart';

/// All color tokens as a ThemeExtension, so they animate smoothly when
/// switching light <-> dark. Use: `context.palette.textSecondary`.
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.background,
    required this.surface,
    required this.surfaceVariant,
    required this.border,
    required this.textPrimary,
    required this.textSecondary,
    required this.primary,
    required this.onPrimary,
    required this.accent,
    required this.accent2,
    required this.ctaStart,
    required this.ctaEnd,
    required this.success,
    required this.error,
  });

  final Color background;
  final Color surface;
  final Color surfaceVariant;
  final Color border;
  final Color textPrimary;
  final Color textSecondary;
  final Color primary;
  final Color onPrimary;

  /// Highlights and gradient end only. Not for body text
  /// (too little contrast on light backgrounds).
  final Color accent;

  /// Third aurora color (cyan). Decoration only.
  final Color accent2;

  /// Gradient call-to-action buttons (white text on top).
  final Color ctaStart;
  final Color ctaEnd;
  final Color success;
  final Color error;

  static const light = AppPalette(
    background: AppColors.backgroundLight,
    surface: AppColors.surfaceLight,
    surfaceVariant: AppColors.surfaceVariantLight,
    border: AppColors.borderLight,
    textPrimary: AppColors.textPrimaryLight,
    textSecondary: AppColors.textSecondaryLight,
    primary: AppColors.primaryLight,
    onPrimary: AppColors.onPrimaryLight,
    accent: AppColors.accentLight,
    accent2: AppColors.accent2Light,
    ctaStart: AppColors.ctaStartLight,
    ctaEnd: AppColors.ctaEndLight,
    success: AppColors.successLight,
    error: AppColors.errorLight,
  );

  static const dark = AppPalette(
    background: AppColors.backgroundDark,
    surface: AppColors.surfaceDark,
    surfaceVariant: AppColors.surfaceVariantDark,
    border: AppColors.borderDark,
    textPrimary: AppColors.textPrimaryDark,
    textSecondary: AppColors.textSecondaryDark,
    primary: AppColors.primaryDark,
    onPrimary: AppColors.onPrimaryDark,
    accent: AppColors.accentDark,
    accent2: AppColors.accent2Dark,
    ctaStart: AppColors.ctaStartDark,
    ctaEnd: AppColors.ctaEndDark,
    success: AppColors.successDark,
    error: AppColors.errorDark,
  );

  /// Aurora: primary -> accent -> accent2. Use sparingly
  /// (hero name, title bars, borders on hover).
  LinearGradient get brandGradient => LinearGradient(
    colors: [primary, accent, accent2],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  /// Gradient for primary buttons (white text).
  LinearGradient get ctaGradient => LinearGradient(
    colors: [ctaStart, ctaEnd],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  @override
  AppPalette copyWith({
    Color? background,
    Color? surface,
    Color? surfaceVariant,
    Color? border,
    Color? textPrimary,
    Color? textSecondary,
    Color? primary,
    Color? onPrimary,
    Color? accent,
    Color? accent2,
    Color? ctaStart,
    Color? ctaEnd,
    Color? success,
    Color? error,
  }) => AppPalette(
    background: background ?? this.background,
    surface: surface ?? this.surface,
    surfaceVariant: surfaceVariant ?? this.surfaceVariant,
    border: border ?? this.border,
    textPrimary: textPrimary ?? this.textPrimary,
    textSecondary: textSecondary ?? this.textSecondary,
    primary: primary ?? this.primary,
    onPrimary: onPrimary ?? this.onPrimary,
    accent: accent ?? this.accent,
    accent2: accent2 ?? this.accent2,
    ctaStart: ctaStart ?? this.ctaStart,
    ctaEnd: ctaEnd ?? this.ctaEnd,
    success: success ?? this.success,
    error: error ?? this.error,
  );

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppPalette(
      background: l(background, other.background),
      surface: l(surface, other.surface),
      surfaceVariant: l(surfaceVariant, other.surfaceVariant),
      border: l(border, other.border),
      textPrimary: l(textPrimary, other.textPrimary),
      textSecondary: l(textSecondary, other.textSecondary),
      primary: l(primary, other.primary),
      onPrimary: l(onPrimary, other.onPrimary),
      accent: l(accent, other.accent),
      accent2: l(accent2, other.accent2),
      ctaStart: l(ctaStart, other.ctaStart),
      ctaEnd: l(ctaEnd, other.ctaEnd),
      success: l(success, other.success),
      error: l(error, other.error),
    );
  }
}

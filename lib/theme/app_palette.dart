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
    success: AppColors.successDark,
    error: AppColors.errorDark,
  );

  /// Primary -> accent, left to right. Use in 1-3 places max
  /// (hero name, primary CTA, section underline).
  LinearGradient get brandGradient => LinearGradient(
        colors: [primary, accent],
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
    Color? success,
    Color? error,
  }) =>
      AppPalette(
        background: background ?? this.background,
        surface: surface ?? this.surface,
        surfaceVariant: surfaceVariant ?? this.surfaceVariant,
        border: border ?? this.border,
        textPrimary: textPrimary ?? this.textPrimary,
        textSecondary: textSecondary ?? this.textSecondary,
        primary: primary ?? this.primary,
        onPrimary: onPrimary ?? this.onPrimary,
        accent: accent ?? this.accent,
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
      success: l(success, other.success),
      error: l(error, other.error),
    );
  }
}

import 'package:flutter/material.dart';

import 'app_palette.dart';
import 'app_tokens.dart';

export 'app_palette.dart';
export 'app_theme.dart';
export 'app_tokens.dart';
export 'app_typography.dart';
export 'theme_controller.dart';

/// Shortcuts: `context.palette`, `context.text`, `context.isMobile` ...
extension ThemeContext on BuildContext {
  AppPalette get palette => Theme.of(this).extension<AppPalette>()!;
  TextTheme get text => Theme.of(this).textTheme;
  Brightness get brightness => Theme.of(this).brightness;
  bool get isDark => brightness == Brightness.dark;

  double get screenWidth => MediaQuery.sizeOf(this).width;
  bool get isMobile => screenWidth < Breakpoints.mobile;
  bool get isTablet =>
      screenWidth >= Breakpoints.mobile && screenWidth < Breakpoints.tablet;
  bool get isDesktop => screenWidth >= Breakpoints.tablet;

  /// True when the user asked the OS to reduce motion.
  bool get reduceMotion => MediaQuery.of(this).disableAnimations;
}

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/theme.dart';

/// Sun / moon button for the nav bar. The icon rotates + fades on switch.
class ThemeToggle extends StatelessWidget {
  const ThemeToggle({super.key});

  @override
  Widget build(BuildContext context) {
    final dark = context.isDark;
    return IconButton(
      tooltip: dark ? 'Switch to light mode' : 'Switch to dark mode',
      onPressed: () => themeController.toggle(context.brightness),
      icon: AnimatedSwitcher(
        duration: AppMotion.themeSwitch,
        switchInCurve: AppMotion.entranceCurve,
        switchOutCurve: AppMotion.entranceCurve,
        transitionBuilder: (child, anim) => RotationTransition(
          turns: Tween(begin: 0.5, end: 1.0).animate(anim),
          child: FadeTransition(opacity: anim, child: child),
        ),
        child: Icon(
          dark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
          key: ValueKey(dark),
          semanticLabel: null,
        ),
      ),
    );
  }
}

/// Text painted with the brand gradient (hero name, max 1-3 uses).
class GradientText extends StatelessWidget {
  const GradientText(this.text, {super.key, this.style});

  final String text;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final gradient = context.palette.brandGradient;
    return ShaderMask(
      blendMode: BlendMode.srcIn,
      shaderCallback: (bounds) => gradient.createShader(
        Rect.fromLTWH(0, 0, bounds.width, math.max(bounds.height, 1)),
      ),
      child: Text(text, style: style),
    );
  }
}

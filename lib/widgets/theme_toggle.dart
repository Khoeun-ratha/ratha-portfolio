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

/// Text painted with the aurora gradient. With [shimmer], the colors drift
/// slowly through the text (hero name only; still with "reduce motion").
class GradientText extends StatefulWidget {
  const GradientText(this.text, {super.key, this.style, this.shimmer = false});

  final String text;
  final TextStyle? style;
  final bool shimmer;

  @override
  State<GradientText> createState() => _GradientTextState();
}

class _GradientTextState extends State<GradientText>
    with SingleTickerProviderStateMixin {
  AnimationController? _c;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final run = widget.shimmer && !context.reduceMotion;
    if (run && _c == null) {
      _c = AnimationController(
        vsync: this,
        duration: const Duration(seconds: 6),
      )..repeat();
    } else if (!run && _c != null) {
      _c!.dispose();
      _c = null;
    }
  }

  @override
  void dispose() {
    _c?.dispose();
    super.dispose();
  }

  Widget _masked(double shift) {
    final p = context.palette;
    // Colors repeat so the sweep loops seamlessly.
    final gradient = LinearGradient(
      colors: [p.primary, p.accent, p.accent2, p.primary],
      stops: const [0, 0.4, 0.7, 1],
      tileMode: TileMode.repeated,
      transform: _SlideGradient(shift),
    );
    return ShaderMask(
      blendMode: BlendMode.srcIn,
      shaderCallback: (bounds) => gradient.createShader(
        Rect.fromLTWH(0, 0, bounds.width, math.max(bounds.height, 1)),
      ),
      child: Text(widget.text, style: widget.style),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = _c;
    if (c == null) return _masked(0);
    return AnimatedBuilder(animation: c, builder: (_, _) => _masked(c.value));
  }
}

class _SlideGradient extends GradientTransform {
  const _SlideGradient(this.shift);

  /// 0..1 of the text width.
  final double shift;

  @override
  Matrix4? transform(Rect bounds, {TextDirection? textDirection}) =>
      Matrix4.translationValues(bounds.width * shift, 0, 0);
}

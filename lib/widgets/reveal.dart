import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:visibility_detector/visibility_detector.dart';

import '../theme/theme.dart';

/// Fades its child in the first time it scrolls into view, either sliding
/// up (default) or popping in with a small spring ([pop]). Plays once.
/// Skipped when "reduce motion" is on.
///
/// Stagger a list:  Reveal(delay: i * AppMotion.staggerMs, child: ...)
class Reveal extends StatelessWidget {
  const Reveal({
    super.key,
    required this.child,
    this.delay = 0,
    this.pop = false,
    this.blur = false,
  });

  final Widget child;

  /// Extra delay in milliseconds.
  final int delay;

  /// Scale up with a spring instead of sliding up (chips, badges).
  final bool pop;

  /// Also come into focus (blur -> sharp). Use on a few large items only.
  final bool blur;

  @override
  Widget build(BuildContext context) {
    if (context.reduceMotion) return child;
    return RevealBuilder(
      builder: (context, visible) {
        var a = child
            .animate(target: visible ? 1 : 0)
            .fadeIn(
              duration: AppMotion.entrance,
              delay: delay.ms,
              curve: AppMotion.entranceCurve,
            );
        if (blur) {
          a = a.blurXY(
            begin: 8,
            end: 0,
            duration: AppMotion.entrance,
            delay: delay.ms,
            curve: AppMotion.entranceCurve,
          );
        }
        return pop
            ? a.scaleXY(
                begin: 0.8,
                end: 1,
                duration: AppMotion.entrance,
                delay: delay.ms,
                curve: Curves.easeOutBack,
              )
            : a.slideY(
                begin: 0.08,
                end: 0,
                duration: AppMotion.entrance,
                delay: delay.ms,
                curve: AppMotion.entranceCurve,
              );
      },
    );
  }
}

/// Calls [builder] with `visible == false` until the widget first scrolls
/// into view, then with `true` forever. For custom one-time effects
/// (count-up numbers, growing bars...).
class RevealBuilder extends StatefulWidget {
  const RevealBuilder({
    super.key,
    required this.builder,
    this.threshold = 0.15,
  });

  final Widget Function(BuildContext context, bool visible) builder;
  final double threshold;

  @override
  State<RevealBuilder> createState() => _RevealBuilderState();
}

class _RevealBuilderState extends State<RevealBuilder> {
  bool _visible = false;
  final _key = UniqueKey(); // created once per state, stays stable

  @override
  Widget build(BuildContext context) {
    if (_visible) return widget.builder(context, true);
    return VisibilityDetector(
      key: _key,
      onVisibilityChanged: (info) {
        if (!_visible && mounted && info.visibleFraction > widget.threshold) {
          setState(() => _visible = true);
        }
      },
      child: widget.builder(context, false),
    );
  }
}

/// Counts a leading number up from 0 when it scrolls into view:
/// "5+" -> 0+ ... 5+, "30+" -> 0+ ... 30+. Non-numbers ("BSc") stay as is.
class CountUpText extends StatelessWidget {
  const CountUpText(this.value, {super.key, this.style});

  final String value;
  final TextStyle? style;

  static final _re = RegExp(r'^(\d+)(.*)$');

  @override
  Widget build(BuildContext context) {
    final m = _re.firstMatch(value.trim());
    if (m == null || context.reduceMotion) return Text(value, style: style);
    final target = int.parse(m.group(1)!);
    final suffix = m.group(2)!;
    return RevealBuilder(
      builder: (context, visible) => TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: visible ? target.toDouble() : 0),
        duration: const Duration(milliseconds: 1400),
        curve: Curves.easeOutCubic,
        builder: (_, v, _) => Text('${v.round()}$suffix', style: style),
      ),
    );
  }
}

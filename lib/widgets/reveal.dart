import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:visibility_detector/visibility_detector.dart';

import '../theme/theme.dart';

/// Fades + slides its child up the first time it scrolls into view
/// (STEP 5B-E). Plays once. Skipped when "reduce motion" is on.
///
/// Stagger a list:  Reveal(delay: i * AppMotion.staggerMs, child: ...)
class Reveal extends StatefulWidget {
  const Reveal({super.key, required this.child, this.delay = 0});

  final Widget child;

  /// Extra delay in milliseconds.
  final int delay;

  @override
  State<Reveal> createState() => _RevealState();
}

class _RevealState extends State<Reveal> {
  bool _visible = false;
  final _key = UniqueKey(); // created once per state, stays stable

  @override
  Widget build(BuildContext context) {
    if (context.reduceMotion) return widget.child;

    return VisibilityDetector(
      key: _key,
      onVisibilityChanged: (info) {
        if (!_visible && mounted && info.visibleFraction > 0.15) {
          setState(() => _visible = true);
        }
      },
      child: widget.child
          .animate(target: _visible ? 1 : 0)
          .fadeIn(
            duration: AppMotion.entrance,
            delay: widget.delay.ms,
            curve: AppMotion.entranceCurve,
          )
          .slideY(
            begin: 0.08,
            end: 0,
            duration: AppMotion.entrance,
            delay: widget.delay.ms,
            curve: AppMotion.entranceCurve,
          ),
    );
  }
}

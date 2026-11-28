import 'package:flutter/material.dart';

import '../theme/theme.dart';

/// Tilts its child slightly towards the mouse (3D perspective) and paints a
/// soft light that follows the cursor. Mouse only: touch and keyboard users
/// get the plain card. Off when "reduce motion" is on.
class TiltSpotlight extends StatefulWidget {
  const TiltSpotlight({
    super.key,
    required this.child,
    this.maxTilt = 0.08,
    this.radius = AppRadius.card,
  });

  final Widget child;

  /// Max rotation in radians (~4.5 degrees).
  final double maxTilt;
  final double radius;

  @override
  State<TiltSpotlight> createState() => _TiltSpotlightState();
}

class _TiltSpotlightState extends State<TiltSpotlight> {
  Offset? _pos; // pointer position, null when outside
  Size _size = Size.zero;

  void _update(Offset local, Size size) => setState(() {
    _pos = local;
    _size = size;
  });

  @override
  Widget build(BuildContext context) {
    if (context.reduceMotion) return widget.child;
    final p = context.palette;

    // -1..1 from the centre
    final nx = _pos == null || _size.width == 0
        ? 0.0
        : (_pos!.dx / _size.width) * 2 - 1;
    final ny = _pos == null || _size.height == 0
        ? 0.0
        : (_pos!.dy / _size.height) * 2 - 1;

    final transform = Matrix4.identity()
      ..setEntry(3, 2, 0.0012) // perspective
      ..rotateX(-ny * widget.maxTilt)
      ..rotateY(nx * widget.maxTilt);

    return MouseRegion(
      onHover: (e) {
        // Real rendered size (a LayoutBuilder in a grid has no height).
        final box = context.findRenderObject() as RenderBox?;
        if (box != null && box.hasSize) _update(e.localPosition, box.size);
      },
      onExit: (_) => setState(() => _pos = null),
      child: TweenAnimationBuilder<Matrix4>(
        tween: Matrix4Tween(end: transform),
        duration: AppMotion.hover,
        curve: AppMotion.hoverCurve,
        builder: (_, m, child) =>
            Transform(alignment: Alignment.center, transform: m, child: child),
        child: Stack(
          // passthrough: the card can still stretch to its row height
          fit: StackFit.passthrough,
          children: [
            widget.child,
            Positioned.fill(
              child: IgnorePointer(
                child: AnimatedOpacity(
                  opacity: _pos == null ? 0 : 1,
                  duration: AppMotion.hover,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(widget.radius),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: RadialGradient(
                          center: Alignment(nx, ny),
                          radius: 0.9,
                          colors: [
                            p.primary.withValues(
                              alpha: context.isDark ? 0.16 : 0.08,
                            ),
                            p.primary.withValues(alpha: 0),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

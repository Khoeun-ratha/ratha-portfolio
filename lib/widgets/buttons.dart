import 'package:flutter/material.dart';

import '../theme/theme.dart';

/// Primary button whose arrow slides right on hover (STEP 5B-E).
class ArrowButton extends StatefulWidget {
  const ArrowButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon = Icons.arrow_forward,
    this.outlined = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData icon;
  final bool outlined;

  @override
  State<ArrowButton> createState() => _ArrowButtonState();
}

class _ArrowButtonState extends State<ArrowButton> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final content = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(widget.label),
        const SizedBox(width: AppSpacing.xs),
        AnimatedSlide(
          offset: Offset(_hover && !context.reduceMotion ? 0.25 : 0, 0),
          duration: AppMotion.hover,
          curve: AppMotion.hoverCurve,
          child: Icon(widget.icon, size: 18),
        ),
      ],
    );
    final p = context.palette;
    final Widget button;
    if (widget.outlined) {
      button = OutlinedButton(
        onPressed: widget.onPressed,
        style: OutlinedButton.styleFrom(
          side: BorderSide(color: _hover ? p.primary : p.border),
          backgroundColor: _hover
              ? p.primary.withValues(alpha: 0.06)
              : Colors.transparent,
        ),
        child: content,
      );
    } else {
      // Aurora CTA: gradient pill with a glow that grows on hover.
      button = AnimatedContainer(
        duration: AppMotion.hover,
        curve: AppMotion.hoverCurve,
        decoration: BoxDecoration(
          gradient: p.ctaGradient,
          borderRadius: AppRadius.pillBorder,
          boxShadow: [
            BoxShadow(
              color: p.ctaEnd.withValues(alpha: _hover ? 0.45 : 0.25),
              blurRadius: _hover ? 28 : 16,
              offset: Offset(0, _hover ? 10 : 6),
            ),
          ],
        ),
        child: FilledButton(
          onPressed: widget.onPressed,
          style: FilledButton.styleFrom(
            backgroundColor: Colors.transparent,
            foregroundColor: Colors.white,
            shadowColor: Colors.transparent,
            overlayColor: Colors.white,
          ),
          child: content,
        ),
      );
    }
    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: AnimatedSlide(
        // lift 2px on hover
        offset: Offset(0, _hover && !context.reduceMotion ? -0.04 : 0),
        duration: AppMotion.hover,
        curve: AppMotion.hoverCurve,
        child: button,
      ),
    );
  }
}

/// Round icon link (GitHub, LinkedIn, email) with tooltip.
class IconLink extends StatelessWidget {
  const IconLink({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.color,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  /// Icon color (defaults to the text color).
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      style: IconButton.styleFrom(
        side: BorderSide(color: p.border),
        hoverColor: p.primary.withValues(alpha: 0.08),
      ),
      icon: Icon(icon, size: 20, color: color ?? p.textPrimary),
    );
  }
}

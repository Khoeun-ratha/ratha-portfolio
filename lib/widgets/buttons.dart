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
    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: widget.outlined
          ? OutlinedButton(onPressed: widget.onPressed, child: content)
          : FilledButton(onPressed: widget.onPressed, child: content),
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
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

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
      icon: Icon(icon, size: 20, color: p.textPrimary),
    );
  }
}

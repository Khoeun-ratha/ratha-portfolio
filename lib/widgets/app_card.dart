import 'package:flutter/material.dart';

import '../theme/theme.dart';

/// Base card: surface color, 12 radius, 1px border,
/// soft shadow in light mode only (STEP 5B-C).
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.lg),
    this.hovered = false,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  /// Set by a MouseRegion parent (e.g. ProjectCard) to lift the card.
  final bool hovered;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return AnimatedContainer(
      duration: AppMotion.hover,
      curve: AppMotion.hoverCurve,
      padding: padding,
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: AppRadius.cardBorder,
        border: Border.all(color: hovered ? p.primary : p.border),
        boxShadow: hovered
            ? AppShadows.cardHover(context.brightness)
            : AppShadows.card(context.brightness),
      ),
      child: child,
    );
  }
}

import 'package:flutter/material.dart';

import '../theme/theme.dart';

/// Base card: surface color, 12 radius, 1px border that turns into the
/// aurora gradient on hover, soft shadow in light mode / soft glow in dark.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.lg),
    this.hovered = false,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  /// Set by a hover parent (e.g. ProjectCard) to lift the card.
  final bool hovered;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final dark = context.isDark;
    // Same gradient type both states, so the border cross-fades smoothly.
    final border = hovered
        ? p.brandGradient
        : LinearGradient(colors: [p.border, p.border]);
    return AnimatedContainer(
      duration: AppMotion.hover,
      curve: AppMotion.hoverCurve,
      padding: const EdgeInsets.all(1), // border width
      decoration: BoxDecoration(
        gradient: border,
        borderRadius: AppRadius.cardBorder,
        boxShadow: hovered
            ? [
                if (dark)
                  BoxShadow(
                    color: p.primary.withValues(alpha: 0.18),
                    blurRadius: 32,
                    offset: const Offset(0, 12),
                  )
                else
                  ...AppShadows.cardHover(context.brightness),
              ]
            : AppShadows.card(context.brightness),
      ),
      child: Container(
        padding: padding,
        decoration: BoxDecoration(
          color: p.surface,
          borderRadius: BorderRadius.circular(AppRadius.card - 1),
        ),
        child: child,
      ),
    );
  }
}

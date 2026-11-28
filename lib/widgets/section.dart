import 'package:flutter/material.dart';

import '../theme/theme.dart';
import 'reveal.dart';

/// Standard page section: vertical padding, side gutter, max width 1200,
/// optional eyebrow + title. Every section uses this, so spacing stays
/// identical.
class Section extends StatelessWidget {
  const Section({
    super.key,
    required this.child,
    this.title,
    this.eyebrow,
    this.subtitle,
    this.background,
  });

  final String? title;

  /// Small label above the title, e.g. "About".
  final String? eyebrow;
  final String? subtitle;
  final Widget child;

  /// e.g. palette.surface to alternate section backgrounds.
  final Color? background;

  @override
  Widget build(BuildContext context) {
    final mobile = context.isMobile;
    return Container(
      width: double.infinity,
      color: background,
      padding: EdgeInsets.symmetric(
        horizontal: mobile ? AppSpacing.gutterMobile : AppSpacing.gutterDesktop,
        vertical: mobile ? AppSpacing.sectionMobile : AppSpacing.sectionDesktop,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppSpacing.maxContentWidth,
          ),
          // Full width, so narrow content stays left-aligned with the
          // other sections instead of being centered.
          child: SizedBox(
            width: double.infinity,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (title != null) ...[
                  Reveal(
                    blur: true,
                    child: SectionTitle(
                      title!,
                      eyebrow: eyebrow,
                      subtitle: subtitle,
                    ),
                  ),
                  SizedBox(height: mobile ? AppSpacing.xl : AppSpacing.xxl),
                ],
                child,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Eyebrow (short gradient bar + small caps label), heading, subtitle.
class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key, this.eyebrow, this.subtitle});

  final String text;
  final String? eyebrow;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            RevealBuilder(
              builder: (context, visible) => AnimatedContainer(
                duration: const Duration(milliseconds: 700),
                curve: AppMotion.entranceCurve,
                width: visible || context.reduceMotion ? 28 : 0,
                height: 3,
                decoration: BoxDecoration(
                  gradient: p.brandGradient,
                  borderRadius: AppRadius.pillBorder,
                ),
              ),
            ),
            if (eyebrow != null) ...[
              const SizedBox(width: AppSpacing.sm),
              Text(
                eyebrow!.toUpperCase(),
                style: context.text.labelMedium?.copyWith(
                  color: p.primary,
                  letterSpacing: 2,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Semantics(
          header: true,
          child: Text(text, style: context.text.headlineLarge),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: AppSpacing.sm),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Text(
              subtitle!,
              style: context.text.bodyLarge?.copyWith(color: p.textSecondary),
            ),
          ),
        ],
      ],
    );
  }
}

/// Lays children out in 1 / 2 / 3 equal columns (mobile / tablet / desktop).
/// Rows size to their content, so cards of different heights are fine.
class ResponsiveGrid extends StatelessWidget {
  const ResponsiveGrid({
    super.key,
    required this.children,
    this.maxColumns = 3,
    this.spacing = AppSpacing.lg,
    this.equalHeight = false,
  });

  final List<Widget> children;
  final int maxColumns;
  final double spacing;

  /// Cards in the same row get the same height (their bottoms line up).
  final bool equalHeight;

  static int columnsFor(double width, int max) {
    final c = width < Breakpoints.mobile
        ? 1
        : width < Breakpoints.tablet - 2 * AppSpacing.gutterDesktop
        ? 2
        : 3;
    return c.clamp(1, max);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        final cols = columnsFor(box.maxWidth, maxColumns);
        final itemWidth = (box.maxWidth - spacing * (cols - 1)) / cols;
        if (equalHeight) {
          return Column(
            children: [
              for (var r = 0; r < children.length; r += cols) ...[
                if (r > 0) SizedBox(height: spacing),
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (var c = 0; c < cols; c++) ...[
                        if (c > 0) SizedBox(width: spacing),
                        Expanded(
                          child: r + c < children.length
                              ? children[r + c]
                              : const SizedBox.shrink(),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ],
          );
        }
        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            for (final c in children) SizedBox(width: itemWidth, child: c),
          ],
        );
      },
    );
  }
}

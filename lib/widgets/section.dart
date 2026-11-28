import 'package:flutter/material.dart';

import '../theme/theme.dart';
import 'reveal.dart';

/// Standard page section: vertical padding, side gutter, max width 1200,
/// optional title. Every section uses this, so spacing stays identical.
class Section extends StatelessWidget {
  const Section({
    super.key,
    required this.child,
    this.title,
    this.subtitle,
    this.background,
  });

  final String? title;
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
                  Reveal(child: SectionTitle(title!, subtitle: subtitle)),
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

/// Heading + short gradient underline (one of the 1-3 gradient uses).
class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key, this.subtitle});

  final String text;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(text, style: context.text.headlineMedium),
        ),
        const SizedBox(height: AppSpacing.sm),
        Container(
          width: 48,
          height: 4,
          decoration: BoxDecoration(
            gradient: p.brandGradient,
            borderRadius: AppRadius.pillBorder,
          ),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: AppSpacing.md),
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
  });

  final List<Widget> children;
  final int maxColumns;
  final double spacing;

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

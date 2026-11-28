import 'package:flutter/material.dart';

import '../theme/theme.dart';
import '../widgets/app_card.dart';
import '../widgets/reveal.dart';
import '../widgets/theme_toggle.dart';

/// TEMPORARY (STEP 5B): shows every design token so both modes can be
/// checked. Replaced by HomePage in STEP 6.
class StylePreviewPage extends StatelessWidget {
  const StylePreviewPage({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final t = context.text;
    final gutter =
        context.isMobile ? AppSpacing.gutterMobile : AppSpacing.gutterDesktop;

    final swatches = <(String, Color)>[
      ('background', p.background),
      ('surface', p.surface),
      ('surfaceVariant', p.surfaceVariant),
      ('border', p.border),
      ('textPrimary', p.textPrimary),
      ('textSecondary', p.textSecondary),
      ('primary', p.primary),
      ('onPrimary', p.onPrimary),
      ('accent', p.accent),
      ('success', p.success),
      ('error', p.error),
    ];

    Widget section(String title, Widget child, {int delay = 0}) => Reveal(
          delay: delay,
          child: Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: t.headlineSmall),
                const SizedBox(height: AppSpacing.md),
                child,
              ],
            ),
          ),
        );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Design system preview'),
        actions: const [ThemeToggle(), SizedBox(width: AppSpacing.xs)],
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(),
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(
          horizontal: gutter,
          vertical: context.isMobile
              ? AppSpacing.sectionMobile
              : AppSpacing.sectionDesktop,
        ),
        child: Center(
          child: ConstrainedBox(
            constraints:
                const BoxConstraints(maxWidth: AppSpacing.maxContentWidth),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Reveal(
                  child: GradientText('Your Name', style: t.displayLarge),
                ),
                Reveal(
                  delay: AppMotion.staggerMs,
                  child: Text('Flutter Developer', style: t.headlineSmall),
                ),
                const SizedBox(height: AppSpacing.xxl),
                section(
                  'Colors',
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: [
                      for (final (name, color) in swatches)
                        _Swatch(name: name, color: color),
                    ],
                  ),
                ),
                section(
                  'Typography',
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Display 56', style: t.displayLarge),
                      Text('Heading 1 - 40', style: t.headlineLarge),
                      Text('Heading 2 - 32', style: t.headlineMedium),
                      Text('Heading 3 - 24', style: t.headlineSmall),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        'Body 16 - Inter. I build fast, clean apps for web '
                        'and mobile, with a focus on simple design.',
                        style: t.bodyMedium,
                      ),
                      Text('Small 14 - Jan 2024 - Present', style: t.bodySmall),
                    ],
                  ),
                ),
                section(
                  'Buttons & chips',
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      FilledButton(
                        onPressed: () {},
                        child: const Text('View projects'),
                      ),
                      OutlinedButton(
                        onPressed: () {},
                        child: const Text('Download CV'),
                      ),
                      TextButton(onPressed: () {}, child: const Text('Link')),
                      for (final (i, s)
                          in ['Flutter', 'Dart', 'Firebase', 'Git'].indexed)
                        Reveal(
                          delay: i * AppMotion.staggerMs,
                          child: Chip(label: Text(s)),
                        ),
                    ],
                  ),
                ),
                section(
                  'Card & input',
                  Wrap(
                    spacing: AppSpacing.lg,
                    runSpacing: AppSpacing.lg,
                    children: [
                      const SizedBox(width: 340, child: _HoverCardDemo()),
                      SizedBox(
                        width: 340,
                        child: Column(
                          children: [
                            const TextField(
                              decoration: InputDecoration(hintText: 'Your name'),
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            TextField(
                              decoration: InputDecoration(
                                hintText: 'Email',
                                errorText: 'Please enter a valid email',
                                errorStyle: TextStyle(color: p.error),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Swatch extends StatelessWidget {
  const _Swatch({required this.name, required this.color});

  final String name;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 120,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 56,
            decoration: BoxDecoration(
              color: color,
              borderRadius: AppRadius.cardBorder,
              border: Border.all(color: context.palette.border),
            ),
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(name, style: context.text.labelSmall),
        ],
      ),
    );
  }
}

class _HoverCardDemo extends StatefulWidget {
  const _HoverCardDemo();

  @override
  State<_HoverCardDemo> createState() => _HoverCardDemoState();
}

class _HoverCardDemoState extends State<_HoverCardDemo> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final t = context.text;
    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: AnimatedScale(
        scale: _hover && !context.reduceMotion ? AppMotion.hoverScale : 1,
        duration: AppMotion.hover,
        curve: AppMotion.hoverCurve,
        child: AppCard(
          hovered: _hover,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Project card', style: t.titleMedium),
              const SizedBox(height: AppSpacing.xs),
              Text('Hover me: scale 1.03, lift, primary border.',
                  style: t.bodySmall),
            ],
          ),
        ),
      ),
    );
  }
}

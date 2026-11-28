import 'package:flutter/material.dart';

import '../models/models.dart';
import '../services/portfolio_repository.dart';
import '../theme/theme.dart';
import '../utils/links.dart';
import '../widgets/app_card.dart';
import '../widgets/async_view.dart';
import '../widgets/buttons.dart';
import '../widgets/reveal.dart';
import '../widgets/section.dart';

/// About: story on the left, an "At a glance" fact card on the right
/// (the quick facts a reviewing engineer or recruiter looks for).
class AboutSection extends StatelessWidget {
  const AboutSection({
    super.key,
    required this.repository,
    required this.onContact,
  });

  final PortfolioRepository repository;
  final VoidCallback onContact;

  @override
  Widget build(BuildContext context) {
    return Section(
      eyebrow: 'About',
      title: 'Who I am',
      background: context.palette.surface,
      child: AsyncView<Profile?>(
        load: repository.profile,
        onRetry: repository.refresh,
        loading: (_) => const Column(
          children: [
            Skeleton(height: 18),
            SizedBox(height: AppSpacing.xs),
            Skeleton(height: 18),
            SizedBox(height: AppSpacing.xs),
            Skeleton(height: 18, width: 300),
          ],
        ),
        builder: (context, profile) {
          if (profile == null || profile.about.trim().isEmpty) {
            return Text('Coming soon.', style: context.text.bodyMedium);
          }
          final story = _Story(profile: profile, onContact: onContact);
          if (profile.facts.isEmpty) return story;
          final card = Reveal(
            delay: 150,
            child: AtAGlance(facts: profile.facts),
          );
          return LayoutBuilder(
            builder: (context, box) => box.maxWidth >= 900
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 7, child: story),
                      const SizedBox(width: AppSpacing.xxl),
                      Expanded(flex: 5, child: card),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      story,
                      const SizedBox(height: AppSpacing.xl),
                      card,
                    ],
                  ),
          );
        },
      ),
    );
  }
}

class _Story extends StatelessWidget {
  const _Story({required this.profile, required this.onContact});

  final Profile profile;
  final VoidCallback onContact;

  @override
  Widget build(BuildContext context) {
    final paragraphs = profile.about
        .split(RegExp(r'\n\s*\n'))
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (i, para) in paragraphs.indexed)
          Reveal(
            delay: i * AppMotion.staggerMs,
            child: Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: Text(
                para,
                style: i == 0
                    ? context.text.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w500,
                      )
                    : context.text.bodyLarge?.copyWith(
                        color: context.palette.textSecondary,
                      ),
              ),
            ),
          ),
        const SizedBox(height: AppSpacing.sm),
        Reveal(
          delay: 200,
          child: Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              ArrowButton(label: 'Get in touch', onPressed: onContact),
              if (linkUri(profile.cvUrl) != null)
                ArrowButton(
                  label: 'Download CV',
                  icon: Icons.download_rounded,
                  outlined: true,
                  onPressed: () => openLink(profile.cvUrl),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Card of label/value rows with icons: Role, Company, Location ...
class AtAGlance extends StatelessWidget {
  const AtAGlance({super.key, required this.facts});

  final List<Fact> facts;

  static IconData iconFor(String key) => switch (key) {
    'work' => Icons.badge_outlined,
    'company' => Icons.apartment_rounded,
    'location' => Icons.location_on_outlined,
    'school' => Icons.school_outlined,
    'language' => Icons.translate_rounded,
    'code' => Icons.code_rounded,
    'available' => Icons.handshake_outlined,
    'time' => Icons.schedule_rounded,
    _ => Icons.check_circle_outline_rounded,
  };

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final t = context.text;
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('At a glance', style: t.titleMedium),
          const SizedBox(height: AppSpacing.md),
          for (final (i, f) in facts.indexed) ...[
            if (i > 0) Divider(height: AppSpacing.lg, color: p.border),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: p.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(iconFor(f.icon), size: 18, color: p.primary),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(f.label, style: t.labelSmall),
                      const SizedBox(height: 2),
                      Text(
                        f.value,
                        style: t.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

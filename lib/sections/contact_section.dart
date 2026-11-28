import 'package:flutter/material.dart';

import '../models/models.dart';
import '../services/portfolio_repository.dart';
import '../theme/theme.dart';
import '../utils/links.dart';
import '../widgets/app_card.dart';
import '../widgets/tilt_spotlight.dart';
import '../widgets/async_view.dart';
import '../widgets/hoverable.dart';
import '../widgets/reveal.dart';
import '../widgets/section.dart';
import 'contact_form.dart';

/// Contact links (email, LinkedIn, GitHub) + contact form (STEP 7).
/// Wide screens: links left, form right. Narrow: form first, links below.
class ContactSection extends StatelessWidget {
  const ContactSection({super.key, required this.repository});

  final PortfolioRepository repository;

  @override
  Widget build(BuildContext context) {
    final links = AsyncView<Profile?>(
      load: repository.profile,
      onRetry: repository.refresh,
      loading: (_) => const Column(
        children: [
          Skeleton(height: 80, radius: AppRadius.card),
          SizedBox(height: AppSpacing.md),
          Skeleton(height: 80, radius: AppRadius.card),
        ],
      ),
      builder: (context, profile) {
        if (profile == null) return const SizedBox.shrink();
        final items = [
          (Icons.mail_outline_rounded, 'Email', profile.email),
          (Icons.work_outline_rounded, 'LinkedIn', profile.linkedin),
          (Icons.code_rounded, 'GitHub', profile.github),
        ].where((c) => linkUri(c.$3) != null).toList();
        return Column(
          children: [
            for (final (i, (icon, label, value)) in items.indexed)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.md),
                child: Reveal(
                  delay: i * AppMotion.staggerMs,
                  child: _ContactTile(icon: icon, label: label, value: value),
                ),
              ),
          ],
        );
      },
    );
    final form = Reveal(delay: 100, child: ContactForm(repository: repository));

    return Section(
      eyebrow: 'Contact',
      title: "Let's work together",
      subtitle: 'Have a project, a job offer or a question? I usually reply within a day.',
      background: context.palette.surface,
      child: LayoutBuilder(
        builder: (context, box) => box.maxWidth >= 860
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 2, child: links),
                  const SizedBox(width: AppSpacing.xl),
                  Expanded(flex: 3, child: form),
                ],
              )
            : Column(
                children: [
                  form,
                  const SizedBox(height: AppSpacing.lg),
                  links,
                ],
              ),
      ),
    );
  }
}

class _ContactTile extends StatelessWidget {
  const _ContactTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  /// "https://www.linkedin.com/in/x/" -> "linkedin.com/in/x"
  static String pretty(String v) => v
      .replaceFirst(RegExp(r'^https?://'), '')
      .replaceFirst(RegExp(r'^www\.'), '')
      .replaceFirst(RegExp(r'/$'), '');

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Hoverable(
      label: '$label: ${pretty(value)}',
      onTap: () => openLink(value),
      builder: (context, hovered) => TiltSpotlight(
        child: AppCard(
          hovered: hovered,
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            children: [
              AnimatedContainer(
                duration: AppMotion.hover,
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: hovered
                      ? p.primary
                      : p.primary.withValues(alpha: 0.12),
                  borderRadius: AppRadius.cardBorder,
                ),
                child: Icon(icon, color: hovered ? p.onPrimary : p.primary),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label, style: context.text.titleSmall),
                    Text(
                      pretty(value),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.bodySmall,
                    ),
                  ],
                ),
              ),
              AnimatedSlide(
                offset: Offset(hovered && !context.reduceMotion ? 0.2 : 0, 0),
                duration: AppMotion.hover,
                child: Icon(
                  Icons.arrow_forward,
                  size: 18,
                  color: p.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

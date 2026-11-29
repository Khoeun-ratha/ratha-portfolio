import 'package:flutter/material.dart';

import '../models/models.dart';
import '../services/portfolio_repository.dart';
import '../theme/theme.dart';
import '../utils/contact_channels.dart';
import '../utils/links.dart';
import '../widgets/app_card.dart';
import '../widgets/tilt_spotlight.dart';
import '../widgets/async_view.dart';
import '../widgets/hoverable.dart';
import '../widgets/reveal.dart';
import '../widgets/section.dart';
import 'contact_form.dart';

/// Contact channels (phone, Telegram, LinkedIn, Facebook, GitHub) with
/// brand logos + contact form (STEP 7).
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
        final items = ContactChannel.of(profile)
            .where((c) => linkUri(c.url) != null)
            .toList();
        return Column(
          children: [
            for (final (i, c) in items.indexed)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm + 4),
                child: Reveal(
                  delay: i * AppMotion.staggerMs,
                  child: _ContactTile(channel: c),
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
  const _ContactTile({required this.channel});

  final ContactChannel channel;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final c = channel;
    final brand = c.brand ?? p.primary;
    final logo = c.colorOn(p.surface, p.textPrimary, p.primary);
    // Filled tile on hover: brand color with a white logo. Near-black
    // brands (GitHub) use the primary so the tile stays visible.
    final fill = brand.computeLuminance() < 0.02 ? p.primary : brand;
    return Hoverable(
      label: '${c.label}: ${c.display}',
      onTap: () => openLink(c.url),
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
                  color: hovered ? fill : fill.withValues(alpha: 0.12),
                  borderRadius: AppRadius.cardBorder,
                  border: Border.all(
                    color: hovered ? fill : fill.withValues(alpha: 0.25),
                  ),
                ),
                child: Icon(
                  c.icon,
                  size: 22,
                  color: hovered ? Colors.white : logo,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(c.label, style: context.text.titleSmall),
                    Text(
                      c.display,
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

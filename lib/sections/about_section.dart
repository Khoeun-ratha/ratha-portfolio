import 'package:flutter/material.dart';

import '../models/models.dart';
import '../services/portfolio_repository.dart';
import '../theme/theme.dart';
import '../utils/links.dart';
import '../widgets/async_view.dart';
import '../widgets/buttons.dart';
import '../widgets/reveal.dart';
import '../widgets/section.dart';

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
      title: 'About me',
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
          final paragraphs = profile.about
              .split(RegExp(r'\n\s*\n'))
              .map((s) => s.trim())
              .where((s) => s.isNotEmpty);
          return ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final (i, para) in paragraphs.indexed)
                  Reveal(
                    delay: i * AppMotion.staggerMs,
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.md),
                      child: Text(para, style: context.text.bodyLarge),
                    ),
                  ),
                const SizedBox(height: AppSpacing.md),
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
            ),
          );
        },
      ),
    );
  }
}

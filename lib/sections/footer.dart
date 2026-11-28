import 'package:flutter/material.dart';

import '../models/models.dart';
import '../services/portfolio_repository.dart';
import '../theme/theme.dart';
import 'hero_section.dart';

class Footer extends StatelessWidget {
  const Footer({
    super.key,
    required this.repository,
    required this.onBackToTop,
  });

  final PortfolioRepository repository;
  final VoidCallback onBackToTop;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final mobile = context.isMobile;
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: p.border)),
      ),
      padding: EdgeInsets.symmetric(
        horizontal: mobile ? AppSpacing.gutterMobile : AppSpacing.gutterDesktop,
        vertical: AppSpacing.xl,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppSpacing.maxContentWidth,
          ),
          child: FutureBuilder<Profile?>(
            future: repository.profile(),
            builder: (context, snap) {
              final profile = snap.data;
              final name = profile?.name ?? '';
              final year = DateTime.now().year;
              return Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: AppSpacing.lg,
                runSpacing: AppSpacing.md,
                children: [
                  Text(
                    '© $year $name · Built with Flutter & Firebase',
                    style: context.text.bodySmall,
                  ),
                  Wrap(
                    spacing: AppSpacing.xs,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      if (profile != null) SocialLinks(profile: profile),
                      TextButton.icon(
                        onPressed: onBackToTop,
                        icon: const Icon(Icons.arrow_upward_rounded, size: 18),
                        label: const Text('Back to top'),
                      ),
                    ],
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

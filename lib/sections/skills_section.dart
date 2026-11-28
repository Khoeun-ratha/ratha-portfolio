import 'package:flutter/material.dart';

import '../models/models.dart';
import '../services/portfolio_repository.dart';
import '../theme/theme.dart';
import '../widgets/app_card.dart';
import '../widgets/async_view.dart';
import '../widgets/hoverable.dart';
import '../widgets/reveal.dart';
import '../widgets/section.dart';

class SkillsSection extends StatelessWidget {
  const SkillsSection({super.key, required this.repository});

  final PortfolioRepository repository;

  /// Group by category, keeping the order skills appear in.
  static Map<String, List<Skill>> group(List<Skill> skills) {
    final groups = <String, List<Skill>>{};
    for (final s in skills) {
      groups.putIfAbsent(s.category, () => []).add(s);
    }
    return groups;
  }

  @override
  Widget build(BuildContext context) {
    return Section(
      eyebrow: 'Skills',
      title: 'Tech stack',
      subtitle: 'Languages, frameworks and tools I use to ship real products.',
      child: AsyncView<List<Skill>>(
        load: repository.skills,
        onRetry: repository.refresh,
        loading: (_) => ResponsiveGrid(
          children: List.generate(
            3,
            (_) => const Skeleton(height: 140, radius: AppRadius.card),
          ),
        ),
        builder: (context, skills) {
          if (skills.isEmpty) {
            return Text('Coming soon.', style: context.text.bodyMedium);
          }
          final groups = group(skills);
          return ResponsiveGrid(
            // 4 groups read better as 2 x 2 than 3 + 1.
            maxColumns: groups.length == 4 || groups.length == 2 ? 2 : 3,
            children: [
              for (final (gi, entry) in groups.entries.indexed)
                Reveal(
                  delay: gi * AppMotion.staggerMs,
                  child: AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(entry.key, style: context.text.titleMedium),
                        const SizedBox(height: AppSpacing.md),
                        Wrap(
                          spacing: AppSpacing.xs,
                          runSpacing: AppSpacing.xs,
                          children: [
                            for (final (i, s) in entry.value.indexed)
                              Reveal(
                                pop: true,
                                delay: gi * AppMotion.staggerMs + 150 + i * 60,
                                child: SkillChip(s.name),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

/// Pill label; border + text turn primary on hover.
class SkillChip extends StatelessWidget {
  const SkillChip(this.label, {super.key, this.dense = false});

  final String label;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Hoverable(
      builder: (context, hovered) => AnimatedContainer(
        duration: AppMotion.hover,
        curve: AppMotion.hoverCurve,
        padding: EdgeInsets.symmetric(
          horizontal: dense ? AppSpacing.sm - 2 : AppSpacing.sm,
          vertical: dense ? AppSpacing.xxs : AppSpacing.xs - 2,
        ),
        decoration: BoxDecoration(
          color: p.surfaceVariant,
          borderRadius: AppRadius.pillBorder,
          border: Border.all(color: hovered ? p.primary : p.surfaceVariant),
        ),
        child: Text(
          label,
          style: (dense ? context.text.labelSmall : context.text.labelMedium)
              ?.copyWith(color: hovered ? p.primary : p.textPrimary),
        ),
      ),
    );
  }
}

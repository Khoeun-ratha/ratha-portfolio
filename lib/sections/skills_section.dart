import 'package:flutter/material.dart';

import '../models/models.dart';
import '../services/portfolio_repository.dart';
import '../theme/theme.dart';
import '../widgets/app_card.dart';
import '../widgets/async_view.dart';
import '../widgets/hoverable.dart';
import '../widgets/reveal.dart';
import '../widgets/section.dart';
import '../widgets/tech_icon.dart';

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
            equalHeight: true,
            // 4 groups read better as 2 x 2 than 3 + 1.
            maxColumns: groups.length == 4 || groups.length == 2 ? 2 : 3,
            children: [
              for (final (gi, entry) in groups.entries.indexed)
                Reveal(
                  delay: gi * AppMotion.staggerMs,
                  child: _CategoryCard(
                    title: entry.key,
                    skills: entry.value,
                    baseDelay: gi * AppMotion.staggerMs,
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _CategoryCard extends StatelessWidget {
  const _CategoryCard({
    required this.title,
    required this.skills,
    required this.baseDelay,
  });

  final String title;
  final List<Skill> skills;
  final int baseDelay;

  static IconData iconFor(String category) {
    final c = category.toLowerCase();
    if (c.contains('language')) return Icons.code_rounded;
    if (c.contains('framework')) return Icons.widgets_outlined;
    if (c.contains('backend') || c.contains('tool')) return Icons.dns_outlined;
    if (c.contains('practice')) return Icons.verified_outlined;
    return Icons.auto_awesome_outlined;
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final t = context.text;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  gradient: p.ctaGradient,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(iconFor(title), size: 18, color: Colors.white),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(child: Text(title, style: t.titleMedium)),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.xs,
                  vertical: 2,
                ),
                decoration: BoxDecoration(
                  color: p.surfaceVariant,
                  borderRadius: AppRadius.pillBorder,
                ),
                child: Text('${skills.length}', style: t.labelSmall),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              for (final (i, s) in skills.indexed)
                Reveal(
                  pop: true,
                  delay: baseDelay + 150 + i * 50,
                  child: SkillTile(s.name),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Logo + name tile. On hover: lifts, border and glow take the brand color,
/// the logo grows slightly.
class SkillTile extends StatelessWidget {
  const SkillTile(this.name, {super.key});

  final String name;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final icon = TechIcon.of(name);
    final color = icon.colorOn(p.surfaceVariant, p.textPrimary, p.primary);
    final reduce = context.reduceMotion;
    return Hoverable(
      builder: (context, hovered) => AnimatedContainer(
        duration: AppMotion.hover,
        curve: AppMotion.hoverCurve,
        transform: Matrix4.translationValues(0, hovered && !reduce ? -3 : 0, 0),
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.xxs + 2,
          AppSpacing.xxs + 2,
          AppSpacing.sm,
          AppSpacing.xxs + 2,
        ),
        decoration: BoxDecoration(
          color: hovered ? color.withValues(alpha: 0.10) : p.surfaceVariant,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: hovered ? color.withValues(alpha: 0.6) : p.border,
          ),
          boxShadow: hovered
              ? [
                  BoxShadow(
                    color: color.withValues(alpha: 0.25),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ]
              : const [],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedScale(
              scale: hovered && !reduce ? 1.12 : 1,
              duration: AppMotion.hover,
              child: Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon.icon, size: 17, color: color),
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            Flexible(
              child: Text(
                name,
                style: context.text.labelMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Tech pill with logo (project / experience cards); border + text turn
/// primary on hover.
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
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            TechLogo(label, size: dense ? 13 : 15, surface: p.surfaceVariant),
            const SizedBox(width: AppSpacing.xxs + 1),
            Flexible(
              child: Text(
                label,
                style:
                    (dense ? context.text.labelSmall : context.text.labelMedium)
                        ?.copyWith(color: hovered ? p.primary : p.textPrimary),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

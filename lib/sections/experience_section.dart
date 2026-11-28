import 'package:flutter/material.dart';

import '../models/models.dart';
import '../services/portfolio_repository.dart';
import '../theme/theme.dart';
import '../utils/links.dart';
import '../widgets/app_card.dart';
import '../widgets/async_view.dart';
import '../widgets/hoverable.dart';
import '../widgets/reveal.dart';
import '../widgets/section.dart';
import 'skills_section.dart';

/// Timeline of roles and education. Each entry is a card with the full
/// detail: company, location, dates, highlights, projects and tech.
class ExperienceSection extends StatelessWidget {
  const ExperienceSection({super.key, required this.repository});

  final PortfolioRepository repository;

  @override
  Widget build(BuildContext context) {
    return Section(
      eyebrow: 'Career',
      title: 'Experience & education',
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 920),
        child: AsyncView<List<Experience>>(
          load: repository.experience,
          onRetry: repository.refresh,
          loading: (_) => const Column(
            children: [
              Skeleton(height: 220, radius: AppRadius.card),
              SizedBox(height: AppSpacing.md),
              Skeleton(height: 96, radius: AppRadius.card),
            ],
          ),
          builder: (context, items) {
            if (items.isEmpty) {
              return Text('Coming soon.', style: context.text.bodyMedium);
            }
            return Column(
              children: [
                for (final (i, e) in items.indexed)
                  Reveal(
                    delay: i * AppMotion.staggerMs,
                    child: _TimelineEntry(
                      item: e,
                      isLast: i == items.length - 1,
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _TimelineEntry extends StatelessWidget {
  const _TimelineEntry({required this.item, required this.isLast});

  final Experience item;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final rail = context.isMobile ? 36.0 : 48.0;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: rail,
            child: Column(
              children: [
                const SizedBox(height: AppSpacing.md),
                Container(
                  width: rail - 8,
                  height: rail - 8,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: item.isEducation ? p.surface : p.primary,
                    border: Border.all(color: p.primary, width: 2),
                    boxShadow: AppShadows.card(context.brightness),
                  ),
                  child: Icon(
                    item.isEducation
                        ? Icons.school_outlined
                        : Icons.work_outline_rounded,
                    size: context.isMobile ? 16 : 20,
                    color: item.isEducation ? p.primary : p.onPrimary,
                  ),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      margin: const EdgeInsets.symmetric(
                        vertical: AppSpacing.xs,
                      ),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [p.primary, p.border],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          SizedBox(width: context.isMobile ? AppSpacing.sm : AppSpacing.md),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : AppSpacing.lg),
              child: Hoverable(
                builder: (context, hovered) => AppCard(
                  hovered: hovered,
                  padding: EdgeInsets.all(
                    context.isMobile ? AppSpacing.md : AppSpacing.lg,
                  ),
                  child: _EntryBody(item: item),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EntryBody extends StatelessWidget {
  const _EntryBody({required this.item});

  final Experience item;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final t = context.text;
    final dates =
        '${formatMonth(item.startDate)} – ${formatMonth(item.endDate)}';

    Widget label(String text) => Padding(
      padding: const EdgeInsets.only(top: AppSpacing.md, bottom: AppSpacing.xs),
      child: Text(
        text.toUpperCase(),
        style: t.labelSmall?.copyWith(
          letterSpacing: 1.5,
          fontWeight: FontWeight.w700,
        ),
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.xs,
          children: [
            Wrap(
              spacing: AppSpacing.xs,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(item.role, style: t.titleLarge),
                if (item.isCurrent)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.xs,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: p.success.withValues(alpha: 0.12),
                      borderRadius: AppRadius.pillBorder,
                    ),
                    child: Text(
                      'Current',
                      style: t.labelSmall?.copyWith(color: p.success),
                    ),
                  ),
              ],
            ),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.sm,
                vertical: AppSpacing.xxs,
              ),
              decoration: BoxDecoration(
                color: p.primary.withValues(alpha: 0.1),
                borderRadius: AppRadius.pillBorder,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.calendar_today_rounded,
                    size: 13,
                    color: p.primary,
                  ),
                  const SizedBox(width: AppSpacing.xxs),
                  Flexible(
                    child: Text(
                      dates,
                      style: t.labelMedium?.copyWith(color: p.primary),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xxs),
        Wrap(
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.xxs,
          children: [
            _Meta(
              icon: item.isEducation
                  ? Icons.account_balance_outlined
                  : Icons.apartment_rounded,
              text: item.company,
            ),
            if (item.location.isNotEmpty)
              _Meta(icon: Icons.location_on_outlined, text: item.location),
          ],
        ),
        if (item.description.trim().isNotEmpty) ...[
          const SizedBox(height: AppSpacing.sm),
          Text(
            item.description,
            style: t.bodyMedium?.copyWith(color: p.textSecondary),
          ),
        ],
        if (item.highlights.isNotEmpty) ...[
          label(item.isEducation ? 'Highlights' : 'What I do'),
          for (final h in item.highlights) _Bullet(h),
        ],
        if (item.projects.isNotEmpty) ...[
          label('Projects'),
          Wrap(
            spacing: AppSpacing.xs - 2,
            runSpacing: AppSpacing.xs - 2,
            children: [for (final pr in item.projects) _ProjectChip(pr)],
          ),
        ],
        if (item.tech.isNotEmpty) ...[
          label('Tech'),
          Wrap(
            spacing: AppSpacing.xs - 2,
            runSpacing: AppSpacing.xs - 2,
            children: [for (final s in item.tech) SkillChip(s, dense: true)],
          ),
        ],
      ],
    );
  }
}

class _Meta extends StatelessWidget {
  const _Meta({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: context.palette.textSecondary),
        const SizedBox(width: AppSpacing.xxs),
        Flexible(child: Text(text, style: context.text.bodySmall)),
      ],
    );
  }
}

/// Bullet with a check icon; "Lead: rest" gets a bold lead-in.
class _Bullet extends StatelessWidget {
  const _Bullet(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final t = context.text.bodyMedium;
    final colon = text.indexOf(':');
    final hasLead = colon > 0 && colon < 40;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 3),
            child: Icon(Icons.check_circle_rounded, size: 16, color: p.primary),
          ),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Text.rich(
              TextSpan(
                style: t?.copyWith(color: p.textSecondary),
                children: hasLead
                    ? [
                        TextSpan(
                          text: text.substring(0, colon + 1),
                          style: TextStyle(
                            color: p.textPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        TextSpan(text: text.substring(colon + 1)),
                      ]
                    : [TextSpan(text: text)],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProjectChip extends StatelessWidget {
  const _ProjectChip(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm - 2,
        vertical: AppSpacing.xxs,
      ),
      decoration: BoxDecoration(
        borderRadius: AppRadius.pillBorder,
        border: Border.all(color: p.primary.withValues(alpha: 0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.rocket_launch_outlined, size: 13, color: p.primary),
          const SizedBox(width: AppSpacing.xxs),
          Flexible(
            child: Text(
              label,
              style: context.text.labelSmall?.copyWith(color: p.primary),
            ),
          ),
        ],
      ),
    );
  }
}

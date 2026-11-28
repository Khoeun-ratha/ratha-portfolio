import 'package:flutter/material.dart';

import '../models/models.dart';
import '../services/portfolio_repository.dart';
import '../theme/theme.dart';
import '../utils/links.dart';
import '../widgets/async_view.dart';
import '../widgets/reveal.dart';
import '../widgets/section.dart';

class ExperienceSection extends StatelessWidget {
  const ExperienceSection({super.key, required this.repository});

  final PortfolioRepository repository;

  @override
  Widget build(BuildContext context) {
    return Section(
      title: 'Experience & education',
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 820),
        child: AsyncView<List<Experience>>(
          load: repository.experience,
          onRetry: repository.refresh,
          loading: (_) => const Column(
            children: [
              Skeleton(height: 96, radius: AppRadius.card),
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
                    child: _TimelineItem(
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

class _TimelineItem extends StatelessWidget {
  const _TimelineItem({required this.item, required this.isLast});

  final Experience item;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final t = context.text;
    final dates =
        '${formatMonth(item.startDate)} – ${formatMonth(item.endDate)}';

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Dot + line
          SizedBox(
            width: 24,
            child: Column(
              children: [
                const SizedBox(height: 6),
                Container(
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: item.isCurrent ? p.primary : p.background,
                    border: Border.all(color: p.primary, width: 2),
                  ),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      margin: const EdgeInsets.symmetric(
                        vertical: AppSpacing.xxs,
                      ),
                      color: p.border,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : AppSpacing.xl),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.xxs,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(item.role, style: t.titleMedium),
                      if (item.isCurrent)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.xs,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: p.primary.withValues(alpha: 0.12),
                            borderRadius: AppRadius.pillBorder,
                          ),
                          child: Text(
                            'Current',
                            style: t.labelSmall?.copyWith(color: p.primary),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xxs),
                  Text('${item.company}  ·  $dates', style: t.bodySmall),
                  if (item.description.trim().isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      item.description,
                      style: t.bodyMedium?.copyWith(color: p.textSecondary),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

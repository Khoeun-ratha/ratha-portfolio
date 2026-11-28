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
import '../widgets/smart_image.dart';
import 'skills_section.dart';

class ProjectsSection extends StatelessWidget {
  const ProjectsSection({super.key, required this.repository});

  final PortfolioRepository repository;

  /// Featured first, then by `order`.
  static List<Project> sorted(List<Project> projects) =>
      [...projects]..sort((a, b) {
        if (a.featured != b.featured) return a.featured ? -1 : 1;
        return a.order.compareTo(b.order);
      });

  @override
  Widget build(BuildContext context) {
    return Section(
      eyebrow: 'Work',
      title: 'Featured projects',
      subtitle: "Real products I've worked on, live and in use.",
      background: context.palette.surface,
      child: AsyncView<List<Project>>(
        load: repository.projects,
        onRetry: repository.refresh,
        loading: (_) => ResponsiveGrid(
          children: List.generate(
            3,
            (_) => const Skeleton(height: 340, radius: AppRadius.card),
          ),
        ),
        builder: (context, projects) {
          if (projects.isEmpty) {
            return Text(
              'Projects coming soon.',
              style: context.text.bodyMedium,
            );
          }
          return ResponsiveGrid(
            children: [
              for (final (i, project) in sorted(projects).indexed)
                Reveal(
                  delay: (i % 3) * AppMotion.staggerMs,
                  child: ProjectCard(project: project),
                ),
            ],
          );
        },
      ),
    );
  }
}

/// Card: image (zooms on hover), title, summary, tech chips, links.
/// Hover / focus: scale 1.03, lift, primary border. Click: details dialog.
class ProjectCard extends StatelessWidget {
  const ProjectCard({super.key, required this.project});

  final Project project;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final t = context.text;
    final reduce = context.reduceMotion;

    return Hoverable(
      label: 'Open details for ${project.title}',
      onTap: () => showProjectDetails(context, project),
      builder: (context, hovered) => AnimatedScale(
        scale: hovered && !reduce ? AppMotion.hoverScale : 1,
        duration: AppMotion.hover,
        curve: AppMotion.hoverCurve,
        child: TiltSpotlight(
          child: AppCard(
            hovered: hovered,
            padding: EdgeInsets.zero,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(AppRadius.card - 1),
                  ),
                  child: AspectRatio(
                    aspectRatio: 16 / 10,
                    child: AnimatedScale(
                      scale: hovered && !reduce ? 1.05 : 1,
                      duration: AppMotion.themeSwitch,
                      curve: AppMotion.hoverCurve,
                      child: ProjectImage(project: project),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (project.featured) ...[
                        const _FeaturedBadge(),
                        const SizedBox(height: AppSpacing.sm),
                      ],
                      Text(project.title, style: t.titleMedium),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        project.summary,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: t.bodyMedium?.copyWith(color: p.textSecondary),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      _TechChips(project.techStack),
                      const SizedBox(height: AppSpacing.sm),
                      ProjectLinks(project: project),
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

/// Screenshot, or a soft gradient tile with the first letter.
class ProjectImage extends StatelessWidget {
  const ProjectImage({super.key, required this.project});

  final Project project;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final letter = project.title.trim().isEmpty
        ? '?'
        : project.title.trim()[0].toUpperCase();
    return SmartImage(
      project.imageUrl,
      semanticLabel: 'Screenshot of ${project.title}',
      placeholder: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              p.primary.withValues(alpha: 0.18),
              p.accent.withValues(alpha: 0.12),
            ],
          ),
        ),
        alignment: Alignment.center,
        child: Text(
          letter,
          style: context.text.displayMedium?.copyWith(
            color: p.primary.withValues(alpha: 0.7),
          ),
        ),
      ),
    );
  }
}

class _FeaturedBadge extends StatelessWidget {
  const _FeaturedBadge();

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xs,
        vertical: 2,
      ),
      decoration: BoxDecoration(
        color: p.primary.withValues(alpha: 0.12),
        borderRadius: AppRadius.pillBorder,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.star_rounded, size: 14, color: p.primary),
          const SizedBox(width: AppSpacing.xxs),
          Text(
            'Featured',
            style: context.text.labelSmall?.copyWith(color: p.primary),
          ),
        ],
      ),
    );
  }
}

class _TechChips extends StatelessWidget {
  const _TechChips(this.tech);

  final List<String> tech;

  @override
  Widget build(BuildContext context) {
    if (tech.isEmpty) return const SizedBox.shrink();
    return Wrap(
      spacing: AppSpacing.xs - 2,
      runSpacing: AppSpacing.xs - 2,
      children: [for (final s in tech) SkillChip(s, dense: true)],
    );
  }
}

/// "Live site" / "Code" text buttons; hidden when the link is empty.
class ProjectLinks extends StatelessWidget {
  const ProjectLinks({super.key, required this.project});

  final Project project;

  @override
  Widget build(BuildContext context) {
    final live = linkUri(project.liveUrl) != null;
    final code = linkUri(project.githubUrl) != null;
    if (!live && !code) return const SizedBox.shrink();
    return Wrap(
      spacing: AppSpacing.xs,
      children: [
        if (live)
          TextButton.icon(
            onPressed: () => openLink(project.liveUrl),
            icon: const Icon(Icons.open_in_new_rounded, size: 18),
            label: const Text('Live site'),
          ),
        if (code)
          TextButton.icon(
            onPressed: () => openLink(project.githubUrl),
            icon: const Icon(Icons.code_rounded, size: 18),
            label: const Text('Code'),
          ),
      ],
    );
  }
}

Future<void> showProjectDetails(BuildContext context, Project project) {
  return showDialog<void>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.55),
    builder: (context) => _ProjectDialog(project: project),
  );
}

class _ProjectDialog extends StatelessWidget {
  const _ProjectDialog({required this.project});

  final Project project;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final t = context.text;
    return Dialog(
      backgroundColor: p.surface,
      insetPadding: const EdgeInsets.all(AppSpacing.md),
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.cardBorder,
        side: BorderSide(color: p.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Stack(
                children: [
                  AspectRatio(
                    aspectRatio: 16 / 9,
                    child: ProjectImage(project: project),
                  ),
                  Positioned(
                    top: AppSpacing.xs,
                    right: AppSpacing.xs,
                    child: IconButton.filledTonal(
                      tooltip: 'Close',
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close),
                    ),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(project.title, style: t.headlineSmall),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      project.summary,
                      style: t.bodyLarge?.copyWith(color: p.textSecondary),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    for (final para in project.description.split(
                      RegExp(r'\n\s*\n'),
                    ))
                      if (para.trim().isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                          child: Text(para.trim(), style: t.bodyMedium),
                        ),
                    const SizedBox(height: AppSpacing.sm),
                    _TechChips(project.techStack),
                    const SizedBox(height: AppSpacing.md),
                    ProjectLinks(project: project),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

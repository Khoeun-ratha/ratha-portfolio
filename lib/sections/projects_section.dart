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
            equalHeight: true,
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
                Expanded(
                  child: Padding(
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
                        const Spacer(),
                        const SizedBox(height: AppSpacing.sm),
                        ProjectLinks(project: project),
                      ],
                    ),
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
/// Card image: the branded cover when the project has one, otherwise the
/// screenshot (or a letter tile). [screenshotFirst] is used by the details
/// dialog to prefer the real screenshot.
class ProjectImage extends StatelessWidget {
  const ProjectImage({
    super.key,
    required this.project,
    this.screenshotFirst = false,
  });

  final Project project;
  final bool screenshotFirst;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final hasShot = project.imageUrl.trim().isNotEmpty;
    if (project.hasCover && !(screenshotFirst && hasShot)) {
      return ProjectCover(project: project);
    }
    final letter = project.title.trim().isEmpty
        ? '?'
        : project.title.trim()[0].toUpperCase();
    return SmartImage(
      project.imageUrl,
      semanticLabel: 'Screenshot of ${project.title}',
      placeholder: project.hasCover
          ? ProjectCover(project: project)
          : Container(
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

/// Branded cover: gradient in the product's colors, soft circles and dots,
/// the logo (or a designed mark) on a white tile with a shadow.
class ProjectCover extends StatelessWidget {
  const ProjectCover({super.key, required this.project});

  final Project project;

  static Color? parseHex(String hex) {
    final h = hex.replaceFirst('#', '').trim();
    final v = int.tryParse(h.length == 6 ? 'FF$h' : h, radix: 16);
    return v == null ? null : Color(v);
  }

  static IconData markFor(String key) => switch (key) {
    'shield' => Icons.shield_outlined,
    'leaf' => Icons.eco_rounded,
    'bag' => Icons.shopping_bag_outlined,
    'book' => Icons.menu_book_rounded,
    'globe' => Icons.public_rounded,
    'chart' => Icons.insights_rounded,
    'phone' => Icons.phone_iphone_rounded,
    _ => Icons.code_rounded,
  };

  /// Cover colors from [Project.colors], or the brand CTA gradient.
  static List<Color> gradientFor(Project project, AppPalette p) {
    final parsed = [for (final c in project.colors) ?parseHex(c)];
    return switch (parsed.length) {
      0 => [p.ctaStart, p.ctaEnd],
      1 => [parsed.first, Color.lerp(parsed.first, Colors.black, 0.35)!],
      _ => parsed,
    };
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final colors = gradientFor(project, p);
    final markColor = colors.first;
    final wide = project.logoWide;
    final hasImage = project.logoUrl.isNotEmpty;

    final logo = ProjectLogo(project: project, color: markColor);

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: colors,
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          const RepaintBoundary(child: CustomPaint(painter: _CoverPainter())),
          // light sheen from the top
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.white.withValues(alpha: 0.14),
                  Colors.white.withValues(alpha: 0),
                ],
                stops: const [0, 0.6],
              ),
            ),
          ),
          if (project.category.isNotEmpty)
            Positioned(
              left: AppSpacing.sm,
              top: AppSpacing.sm,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.xs + 2,
                  vertical: 3,
                ),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.22),
                  borderRadius: AppRadius.pillBorder,
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.28),
                  ),
                ),
                child: Text(
                  project.category,
                  style: context.text.labelSmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.3,
                  ),
                ),
              ),
            ),
          Center(
            child: Container(
              width: wide ? 188 : (hasImage ? 104 : 88),
              height: wide ? 80 : (hasImage ? 104 : 88),
              padding: EdgeInsets.all(wide ? 10 : (hasImage ? 12 : 18)),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.28),
                    blurRadius: 28,
                    offset: const Offset(0, 12),
                  ),
                ],
              ),
              child: logo,
            ),
          ),
        ],
      ),
    );
  }
}

/// The product logo image, or the designed mark when there is none.
class ProjectLogo extends StatelessWidget {
  const ProjectLogo({super.key, required this.project, required this.color});

  final Project project;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final mark = ProjectCover.markFor(project.logoIcon);
    if (project.logoUrl.isNotEmpty) {
      return SmartImage(
        project.logoUrl,
        fit: BoxFit.contain,
        semanticLabel: '${project.title} logo',
        placeholder: FittedBox(child: Icon(mark, color: color)),
      );
    }
    return FittedBox(
      child: Icon(mark, color: color, semanticLabel: '${project.title} logo'),
    );
  }
}

/// Logo on a white rounded tile with a ring in the product color. Used in
/// the details dialog header.
class ProjectLogoTile extends StatelessWidget {
  const ProjectLogoTile({super.key, required this.project, this.height = 64});

  final Project project;
  final double height;

  @override
  Widget build(BuildContext context) {
    final colors = ProjectCover.gradientFor(project, context.palette);
    final wide = project.logoWide;
    final hasImage = project.logoUrl.isNotEmpty;
    return Container(
      width: wide ? height * 2.2 : height,
      height: height,
      padding: EdgeInsets.all(
        wide ? height * 0.14 : (hasImage ? height * 0.14 : height * 0.22),
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(height * 0.26),
        border: Border.all(
          color: colors.first.withValues(alpha: 0.35),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: colors.first.withValues(alpha: 0.25),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ProjectLogo(project: project, color: colors.first),
    );
  }
}

/// Decorative rings and dots in white, low opacity.
class _CoverPainter extends CustomPainter {
  const _CoverPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = Colors.white.withValues(alpha: 0.12);
    for (final r in [0.28, 0.42, 0.56]) {
      canvas.drawCircle(Offset(w * 0.5, h * 0.5), w * r, ring);
    }
    canvas.drawCircle(
      Offset(w * 0.95, h * 0.05),
      w * 0.32,
      Paint()..color = Colors.white.withValues(alpha: 0.07),
    );
    canvas.drawCircle(
      Offset(w * 0.02, h * 1.0),
      w * 0.26,
      Paint()..color = Colors.black.withValues(alpha: 0.10),
    );
    final dot = Paint()..color = Colors.white.withValues(alpha: 0.16);
    const gap = 18.0;
    for (var y = gap; y < h * 0.45; y += gap) {
      for (var x = gap; x < w * 0.30; x += gap) {
        canvas.drawCircle(Offset(x, y), 1.1, dot);
      }
    }
  }

  @override
  bool shouldRepaint(_CoverPainter oldDelegate) => false;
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
                    child: ProjectImage(
                      project: project,
                      screenshotFirst: true,
                    ),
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
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        if (project.hasCover) ...[
                          ProjectLogoTile(project: project),
                          const SizedBox(width: AppSpacing.md),
                        ],
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (project.category.isNotEmpty) ...[
                                Text(
                                  project.category.toUpperCase(),
                                  style: t.labelSmall?.copyWith(
                                    color: p.primary,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 1.2,
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.xxs),
                              ],
                              Text(project.title, style: t.headlineSmall),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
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

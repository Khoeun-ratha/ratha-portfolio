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
import '../widgets/tech_icon.dart';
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
                        Wrap(
                          spacing: AppSpacing.sm,
                          runSpacing: AppSpacing.xs,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            if (project.featured) const _FeaturedBadge(),
                            PlatformRow(project: project),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Text(project.title, style: t.titleMedium),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          project.summary,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: t.bodyMedium?.copyWith(color: p.textSecondary),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        _TechChips(project.allTech, max: 5),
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
          // Clipped: the rings are larger than the cover and would
          // otherwise paint over the dialog text below it.
          const ClipRect(
            child: RepaintBoundary(
              child: CustomPaint(painter: _CoverPainter()),
            ),
          ),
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
          if (project.hasWeb && project.hasMobile)
            Positioned(
              right: AppSpacing.sm,
              bottom: AppSpacing.sm,
              child: _CoverPill(
                icons: const [
                  Icons.language_rounded,
                  Icons.phone_iphone_rounded,
                ],
                label: 'Web + Mobile',
              ),
            )
          else if (project.hasMobile)
            Positioned(
              right: AppSpacing.sm,
              bottom: AppSpacing.sm,
              child: _CoverPill(
                icons: const [Icons.phone_iphone_rounded],
                label: 'Mobile app',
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
  const _TechChips(this.tech, {this.max});

  final List<String> tech;

  /// Show at most this many, then a "+N" chip.
  final int? max;

  @override
  Widget build(BuildContext context) {
    if (tech.isEmpty) return const SizedBox.shrink();
    final p = context.palette;
    final shown = max == null || tech.length <= max! ? tech : tech.take(max!);
    final more = tech.length - shown.length;
    return Wrap(
      spacing: AppSpacing.xs - 2,
      runSpacing: AppSpacing.xs - 2,
      children: [
        for (final s in shown) SkillChip(s, dense: true),
        if (more > 0)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: p.surfaceVariant,
              borderRadius: AppRadius.pillBorder,
              border: Border.all(color: p.border),
            ),
            child: Text(
              '+$more',
              style: context.text.labelSmall?.copyWith(
                color: p.textSecondary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
      ],
    );
  }
}

/// "Web · Android · iOS" with small logos.
class PlatformRow extends StatelessWidget {
  const PlatformRow({super.key, required this.project});

  final Project project;

  static IconData iconFor(String platform) => switch (platform) {
    'Android' => TechLogos.android,
    'iOS' => TechLogos.apple,
    'Mobile' => Icons.phone_iphone_rounded,
    _ => Icons.language_rounded,
  };

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final list = project.platforms;
    if (list.isEmpty) return const SizedBox.shrink();
    final style = context.text.labelSmall?.copyWith(
      color: p.textSecondary,
      fontWeight: FontWeight.w600,
    );
    return Semantics(
      label: 'Platforms: ${list.join(', ')}',
      child: ExcludeSemantics(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final (i, name) in list.indexed) ...[
              if (i > 0)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: Container(
                    width: 3,
                    height: 3,
                    decoration: BoxDecoration(
                      color: p.textSecondary.withValues(alpha: 0.6),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              Icon(iconFor(name), size: 13, color: p.textSecondary),
              const SizedBox(width: 4),
              Text(name, style: style),
            ],
          ],
        ),
      ),
    );
  }
}

/// Frosted pill on the cover, e.g. [web][phone] "Web + Mobile".
class _CoverPill extends StatelessWidget {
  const _CoverPill({required this.icons, required this.label});

  final List<IconData> icons;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.28),
        borderRadius: AppRadius.pillBorder,
        border: Border.all(color: Colors.white.withValues(alpha: 0.30)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final i in icons)
            Padding(
              padding: const EdgeInsets.only(right: 3),
              child: Icon(i, size: 13, color: Colors.white),
            ),
          const SizedBox(width: 2),
          Text(
            label,
            style: context.text.labelSmall?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }
}

/// "Live site" / "Code" text buttons and App Store / Google Play logo
/// buttons; each hidden when its link is empty.
class ProjectLinks extends StatelessWidget {
  const ProjectLinks({super.key, required this.project});

  final Project project;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final live = linkUri(project.liveUrl) != null;
    final code = linkUri(project.githubUrl) != null;
    final ios = linkUri(project.appStoreUrl) != null;
    final android = linkUri(project.playStoreUrl) != null;
    if (!live && !code && !ios && !android) return const SizedBox.shrink();
    Widget store(IconData icon, Color brand, String tip, String url) =>
        IconButton(
          tooltip: tip,
          onPressed: () => openLink(url),
          style: IconButton.styleFrom(
            side: BorderSide(color: p.border),
            hoverColor: p.primary.withValues(alpha: 0.08),
          ),
          icon: Icon(
            icon,
            size: 18,
            color: TechIcon(
              icon,
              brand,
            ).colorOn(p.surface, p.textPrimary, p.primary),
          ),
        );
    return Wrap(
      spacing: AppSpacing.xs,
      crossAxisAlignment: WrapCrossAlignment.center,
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
        if (ios)
          store(
            TechLogos.apple,
            TechColors.apple,
            'iOS app on the App Store',
            project.appStoreUrl,
          ),
        if (android)
          store(
            TechLogos.googleplay,
            const Color(0xff01875f),
            'Android app on Google Play',
            project.playStoreUrl,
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
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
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
                    for (final para in _paragraphs(project).main)
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                        child: _LeadText(para),
                      ),
                    const SizedBox(height: AppSpacing.sm),
                    PlatformPanels(
                      project: project,
                      mobileNote: _paragraphs(project).mobile,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    if (project.hasCover &&
                        project.imageUrl.trim().isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        'PREVIEW · DESKTOP & MOBILE',
                        style: t.labelSmall?.copyWith(
                          color: p.textSecondary,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.2,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: DecoratedBox(
                          position: DecorationPosition.foreground,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: p.border),
                          ),
                          child: AspectRatio(
                            aspectRatio: 16 / 9,
                            child: ProjectImage(
                              project: project,
                              screenshotFirst: true,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                    ],
                    if (linkUri(project.githubUrl) != null)
                      TextButton.icon(
                        onPressed: () => openLink(project.githubUrl),
                        icon: const Icon(Icons.code_rounded, size: 18),
                        label: const Text('Code'),
                      ),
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

/// Description split into the main paragraphs and the "Mobile app: ..."
/// paragraph (shown inside the mobile panel instead).
({List<String> main, String mobile}) _paragraphs(Project project) {
  final main = <String>[];
  var mobile = '';
  for (final raw in project.description.split(RegExp(r'\n\s*\n'))) {
    final para = raw.trim();
    if (para.isEmpty) continue;
    if (para.startsWith('Mobile app:')) {
      final rest = para.substring('Mobile app:'.length).trim();
      mobile = rest.isEmpty ? rest : rest[0].toUpperCase() + rest.substring(1);
    } else {
      main.add(para);
    }
  }
  return (main: main, mobile: mobile);
}

/// "Features: report a crime..." with the lead-in in bold.
class _LeadText extends StatelessWidget {
  const _LeadText(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final t = context.text;
    final m = RegExp(r'^([A-Z][A-Za-z ]{1,20}):\s').firstMatch(text);
    if (m == null) return Text(text, style: t.bodyMedium);
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: '${m.group(1)}  ',
            style: t.bodyMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: context.palette.primary,
            ),
          ),
          TextSpan(text: text.substring(m.end)),
        ],
      ),
      style: t.bodyMedium,
    );
  }
}

/// Details dialog: one panel per platform. Web: stack + "Visit website".
/// Mobile (Flutter): stack, note, App Store / Google Play badges.
/// Side by side when there is room, stacked on phones.
class PlatformPanels extends StatelessWidget {
  const PlatformPanels({
    super.key,
    required this.project,
    this.mobileNote = '',
  });

  final Project project;
  final String mobileNote;

  @override
  Widget build(BuildContext context) {
    final web = project.hasWeb || project.techStack.isNotEmpty
        ? _Panel(
            icon: Icons.language_rounded,
            title: 'Web app',
            subtitle: project.hasWeb
                ? ContactHost.of(project.liveUrl)
                : 'Browser',
            tech: project.techStack,
            actions: [
              if (linkUri(project.liveUrl) != null)
                FilledButton.tonalIcon(
                  onPressed: () => openLink(project.liveUrl),
                  icon: const Icon(Icons.open_in_new_rounded, size: 16),
                  label: const Text('Visit website'),
                ),
            ],
          )
        : null;
    final mobile = project.hasMobile
        ? _Panel(
            icon: Icons.phone_iphone_rounded,
            title: 'Mobile app',
            subtitle: [
              if (project.mobileTech.isNotEmpty) project.mobileTech.first,
              [
                if (project.playStoreUrl.isNotEmpty) 'Android',
                if (project.appStoreUrl.isNotEmpty) 'iOS',
              ].join(' & '),
            ].where((s) => s.isNotEmpty).join(' · '),
            tech: project.mobileTech,
            note: mobileNote,
            actions: [
              if (linkUri(project.appStoreUrl) != null)
                StoreBadge.appStore(project.appStoreUrl),
              if (linkUri(project.playStoreUrl) != null)
                StoreBadge.googlePlay(project.playStoreUrl),
            ],
          )
        : null;
    final panels = [?web, ?mobile];
    if (panels.isEmpty) return const SizedBox.shrink();
    return LayoutBuilder(
      builder: (context, box) {
        if (panels.length == 2 && box.maxWidth >= 560) {
          return IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: panels[0]),
                const SizedBox(width: AppSpacing.md),
                Expanded(child: panels[1]),
              ],
            ),
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, panel) in panels.indexed) ...[
              if (i > 0) const SizedBox(height: AppSpacing.md),
              panel,
            ],
          ],
        );
      },
    );
  }
}

/// "https://www.globeso.com/x" -> "globeso.com"
abstract final class ContactHost {
  static String of(String url) {
    final host = Uri.tryParse(url.trim())?.host ?? '';
    return host.replaceFirst(RegExp(r'^www\.'), '');
  }
}

class _Panel extends StatelessWidget {
  const _Panel({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.tech,
    required this.actions,
    this.note = '',
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final List<String> tech;
  final List<Widget> actions;
  final String note;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final t = context.text;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: p.surfaceVariant.withValues(alpha: 0.6),
        borderRadius: AppRadius.cardBorder,
        border: Border.all(color: p.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  gradient: p.brandGradient,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(icon, size: 20, color: Colors.white),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: t.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (subtitle.isNotEmpty)
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: t.bodySmall?.copyWith(color: p.textSecondary),
                      ),
                  ],
                ),
              ),
            ],
          ),
          if (note.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              note,
              style: t.bodySmall?.copyWith(color: p.textSecondary, height: 1.5),
            ),
          ],
          if (tech.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            _TechChips(tech),
          ],
          if (actions.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: actions,
            ),
          ],
        ],
      ),
    );
  }
}

/// Black store badge: logo + "Download on the / App Store".
class StoreBadge extends StatelessWidget {
  const StoreBadge({
    super.key,
    required this.icon,
    required this.small,
    required this.big,
    required this.url,
    required this.tooltip,
  });

  factory StoreBadge.appStore(String url) => StoreBadge(
    icon: TechLogos.apple,
    small: 'Download on the',
    big: 'App Store',
    url: url,
    tooltip: 'iOS app on the App Store',
  );

  factory StoreBadge.googlePlay(String url) => StoreBadge(
    icon: TechLogos.googleplay,
    small: 'Get it on',
    big: 'Google Play',
    url: url,
    tooltip: 'Android app on Google Play',
  );

  final IconData icon;
  final String small;
  final String big;
  final String url;
  final String tooltip;

  @override
  Widget build(BuildContext context) {
    final t = context.text;
    return Hoverable(
      label: tooltip,
      onTap: () => openLink(url),
      builder: (context, hovered) => AnimatedContainer(
        duration: AppMotion.hover,
        transform: Matrix4.translationValues(
          0,
          hovered && !context.reduceMotion ? -2 : 0,
          0,
        ),
        padding: const EdgeInsets.fromLTRB(10, 6, 14, 6),
        decoration: BoxDecoration(
          color: Colors.black,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: Colors.white.withValues(alpha: hovered ? 0.55 : 0.22),
          ),
          boxShadow: hovered
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.30),
                    blurRadius: 14,
                    offset: const Offset(0, 6),
                  ),
                ]
              : const [],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 22, color: Colors.white),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  small,
                  style: t.labelSmall?.copyWith(
                    color: Colors.white.withValues(alpha: 0.85),
                    fontSize: 9.5,
                    height: 1.1,
                  ),
                ),
                Text(
                  big,
                  style: t.titleSmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    height: 1.15,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

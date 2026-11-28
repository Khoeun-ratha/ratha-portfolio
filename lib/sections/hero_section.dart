import 'dart:math' as math;

import 'package:animated_text_kit/animated_text_kit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../models/models.dart';
import '../services/portfolio_repository.dart';
import '../theme/theme.dart';
import '../utils/links.dart';
import '../widgets/async_view.dart';
import '../widgets/buttons.dart';
import '../widgets/reveal.dart';
import '../widgets/smart_image.dart';
import '../widgets/theme_toggle.dart';
import 'page_section.dart';

class HeroSection extends StatelessWidget {
  const HeroSection({
    super.key,
    required this.repository,
    required this.onViewProjects,
    required this.onContact,
  });

  final PortfolioRepository repository;
  final VoidCallback onViewProjects;
  final VoidCallback onContact;

  @override
  Widget build(BuildContext context) {
    final mobile = context.isMobile;
    final screenH = MediaQuery.sizeOf(context).height;
    return Stack(
      children: [
        const Positioned.fill(child: IgnorePointer(child: _Aurora())),
        Positioned.fill(
          child: IgnorePointer(
            child: RepaintBoundary(
              child: CustomPaint(
                painter: _DotGridPainter(
                  color: context.palette.textSecondary,
                  glow: context.palette.primary,
                ),
              ),
            ),
          ),
        ),
        _heroBody(context, mobile, screenH),
      ],
    );
  }

  Widget _heroBody(BuildContext context, bool mobile, double screenH) {
    return Container(
      width: double.infinity,
      constraints: BoxConstraints(minHeight: math.min(screenH, 900)),
      padding: EdgeInsets.fromLTRB(
        mobile ? AppSpacing.gutterMobile : AppSpacing.gutterDesktop,
        kNavHeight + (mobile ? AppSpacing.xl : AppSpacing.xxl),
        mobile ? AppSpacing.gutterMobile : AppSpacing.gutterDesktop,
        mobile ? AppSpacing.sectionMobile : AppSpacing.xxxl,
      ),
      alignment: Alignment.center,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppSpacing.maxContentWidth),
        child: AsyncView<Profile?>(
          load: repository.profile,
          onRetry: repository.refresh,
          loading: (_) => const _HeroSkeleton(),
          builder: (context, profile) => profile == null
              ? const _ComingSoon()
              : _HeroContent(
                  profile: profile,
                  onViewProjects: onViewProjects,
                  onContact: onContact,
                ),
        ),
      ),
    );
  }
}

class _HeroContent extends StatelessWidget {
  const _HeroContent({
    required this.profile,
    required this.onViewProjects,
    required this.onContact,
  });

  final Profile profile;
  final VoidCallback onViewProjects;
  final VoidCallback onContact;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final t = context.text;
    final wide = context.screenWidth >= Breakpoints.tablet - 200;
    final hasCv = linkUri(profile.cvUrl) != null;
    final align = wide ? WrapAlignment.start : WrapAlignment.center;

    var i = 0;
    Widget line(Widget child) =>
        Reveal(delay: 100 + (i++) * 90, blur: true, child: child);

    final text = Column(
      crossAxisAlignment: wide
          ? CrossAxisAlignment.start
          : CrossAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (profile.availability.isNotEmpty || profile.location.isNotEmpty)
          line(
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              alignment: align,
              children: [
                if (profile.availability.isNotEmpty)
                  _AvailabilityPill(profile.availability),
                if (profile.location.isNotEmpty)
                  _InfoPill(
                    icon: Icons.location_on_outlined,
                    text: profile.location,
                  ),
              ],
            ),
          ),
        const SizedBox(height: AppSpacing.lg),
        line(
          Text(
            "Hi, I'm",
            style: t.titleMedium?.copyWith(color: p.textSecondary),
          ),
        ),
        const SizedBox(height: AppSpacing.xxs),
        line(
          GradientText(
            profile.name,
            shimmer: true,
            style: t.displayLarge?.copyWith(fontWeight: FontWeight.w800),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        line(_Roles(roles: profile.title, center: !wide)),
        const SizedBox(height: AppSpacing.md),
        line(
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Text(
              profile.headline,
              textAlign: wide ? TextAlign.start : TextAlign.center,
              style: t.bodyLarge?.copyWith(color: p.textSecondary),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        line(
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            alignment: align,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              ArrowButton(label: 'View projects', onPressed: onViewProjects),
              if (hasCv)
                ArrowButton(
                  label: 'Download CV',
                  icon: Icons.download_rounded,
                  outlined: true,
                  onPressed: () => openLink(profile.cvUrl),
                )
              else
                ArrowButton(
                  label: 'Get in touch',
                  outlined: true,
                  onPressed: onContact,
                ),
              SocialLinks(profile: profile),
            ],
          ),
        ),
        if (profile.stats.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.xxl),
          line(_StatsRow(profile.stats, center: !wide)),
        ],
      ],
    );

    final photo = Reveal(
      child: LayoutBuilder(
        builder: (context, box) {
          final max = box.maxWidth.isFinite ? box.maxWidth : 480.0;
          final size = math.min(wide ? 320.0 : 220.0, max / 1.4);
          return _HeroPhoto(
            profile: profile,
            size: size,
            showBadges: !context.isMobile,
          );
        },
      ),
    );

    if (wide) {
      return Row(
        children: [
          Expanded(flex: 7, child: text),
          const SizedBox(width: AppSpacing.xl),
          Expanded(flex: 5, child: Center(child: photo)),
        ],
      );
    }
    return Column(
      children: [
        photo,
        const SizedBox(height: AppSpacing.lg),
        text,
      ],
    );
  }
}

/// Green "open to work" pill with a softly pulsing dot.
class _AvailabilityPill extends StatelessWidget {
  const _AvailabilityPill(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final c = context.palette.success;
    Widget dot = Container(
      width: 8,
      height: 8,
      decoration: BoxDecoration(color: c, shape: BoxShape.circle),
    );
    if (!context.reduceMotion) {
      dot = Stack(
        alignment: Alignment.center,
        children: [
          Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(color: c, shape: BoxShape.circle),
              )
              .animate(onPlay: (a) => a.repeat())
              .scaleXY(begin: 1, end: 2.6, duration: 1600.ms)
              .fadeOut(duration: 1600.ms),
          dot,
        ],
      );
    }
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xxs + 2,
      ),
      decoration: BoxDecoration(
        color: c.withValues(alpha: 0.1),
        borderRadius: AppRadius.pillBorder,
        border: Border.all(color: c.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(width: 12, height: 12, child: Center(child: dot)),
          const SizedBox(width: AppSpacing.xs),
          Flexible(
            child: Text(
              text,
              style: context.text.labelMedium?.copyWith(
                color: c,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoPill extends StatelessWidget {
  const _InfoPill({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xxs + 2,
      ),
      decoration: BoxDecoration(
        color: p.surfaceVariant,
        borderRadius: AppRadius.pillBorder,
        border: Border.all(color: p.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: p.textSecondary),
          const SizedBox(width: AppSpacing.xxs),
          Flexible(child: Text(text, style: context.text.labelMedium)),
        ],
      ),
    );
  }
}

/// Key numbers, separated by thin dividers: 5+ | Live products ...
class _StatsRow extends StatelessWidget {
  const _StatsRow(this.stats, {required this.center});

  final List<Stat> stats;
  final bool center;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final t = context.text;
    return Wrap(
      alignment: center ? WrapAlignment.center : WrapAlignment.start,
      runSpacing: AppSpacing.md,
      children: [
        for (final (i, s) in stats.indexed)
          Container(
            padding: EdgeInsets.only(
              left: i == 0 ? 0 : AppSpacing.lg,
              right: AppSpacing.lg,
            ),
            decoration: BoxDecoration(
              border: i == 0
                  ? null
                  : Border(left: BorderSide(color: p.border, width: 1.5)),
            ),
            child: Column(
              crossAxisAlignment: center
                  ? CrossAxisAlignment.center
                  : CrossAxisAlignment.start,
              children: [
                CountUpText(
                  s.value,
                  style: t.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: p.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 140),
                  child: Text(
                    s.label,
                    textAlign: center ? TextAlign.center : TextAlign.start,
                    style: t.bodySmall,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Three soft aurora lights (blue, violet, cyan) behind the hero.
/// Static on purpose: animating them repainted the whole hero every frame
/// (measured ~36 fps), for motion nobody could really see.
class _Aurora extends StatelessWidget {
  const _Aurora();

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final a = context.isDark ? 0.22 : 0.10;
    return RepaintBoundary(
      child: CustomPaint(
        painter: _AuroraPainter(
          t: const AlwaysStoppedAnimation(0.08),
          colors: [
            p.primary.withValues(alpha: a),
            p.accent.withValues(alpha: a),
            p.accent2.withValues(alpha: a * 0.8),
          ],
        ),
      ),
    );
  }
}

class _AuroraPainter extends CustomPainter {
  _AuroraPainter({required this.t, required this.colors}) : super(repaint: t);

  final Animation<double> t;
  final List<Color> colors;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final a = t.value * 2 * math.pi;
    // Each light moves on its own slow loop.
    final blobs = [
      (
        Offset(
          w * (0.70 + 0.08 * math.cos(a)),
          h * (0.30 + 0.10 * math.sin(a)),
        ),
        0.42,
      ),
      (
        Offset(
          w * (0.88 + 0.06 * math.sin(a * 2)),
          h * (0.62 + 0.08 * math.cos(a)),
        ),
        0.36,
      ),
      (
        Offset(
          w * (0.20 + 0.10 * math.sin(a)),
          h * (0.80 + 0.06 * math.cos(a * 2)),
        ),
        0.32,
      ),
    ];
    for (var i = 0; i < blobs.length; i++) {
      final (c, r) = blobs[i];
      final radius = size.longestSide * r;
      canvas.drawCircle(
        c,
        radius,
        Paint()
          ..shader = RadialGradient(
            colors: [colors[i], colors[i].withValues(alpha: 0)],
          ).createShader(Rect.fromCircle(center: c, radius: radius)),
      );
    }
  }

  @override
  bool shouldRepaint(_AuroraPainter old) => old.colors != colors;
}

/// Faint dot grid that fades out from a soft glow at the top right.
class _DotGridPainter extends CustomPainter {
  _DotGridPainter({required this.color, required this.glow});

  final Color color;
  final Color glow;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width * 0.75, size.height * 0.35);
    final maxD = size.longestSide * 0.7;
    const gap = 26.0;
    final dot = Paint();
    for (var y = gap / 2; y < size.height; y += gap) {
      for (var x = gap / 2; x < size.width; x += gap) {
        final d = (Offset(x, y) - center).distance / maxD;
        final a = (1 - d).clamp(0.0, 1.0) * 0.22;
        if (a < 0.02) continue;
        dot.color = color.withValues(alpha: a);
        canvas.drawCircle(Offset(x, y), 1.1, dot);
      }
    }
  }

  @override
  bool shouldRepaint(_DotGridPainter old) =>
      old.color != color || old.glow != glow;
}

/// GitHub / LinkedIn / email icon buttons (hidden when a link is empty).
class SocialLinks extends StatelessWidget {
  const SocialLinks({super.key, required this.profile, this.center = false});

  final Profile profile;
  final bool center;

  @override
  Widget build(BuildContext context) {
    final links = [
      (Icons.code_rounded, 'GitHub', profile.github),
      (Icons.work_outline_rounded, 'LinkedIn', profile.linkedin),
      (Icons.mail_outline_rounded, 'Email', profile.email),
    ].where((l) => linkUri(l.$3) != null);
    return Wrap(
      spacing: AppSpacing.xs,
      alignment: center ? WrapAlignment.center : WrapAlignment.start,
      children: [
        for (final (icon, label, url) in links)
          IconLink(icon: icon, tooltip: label, onPressed: () => openLink(url)),
      ],
    );
  }
}

/// Typing effect through the roles in profile.title
/// ("Flutter Developer, UI Designer"). Types the list twice, then stays.
class _Roles extends StatelessWidget {
  const _Roles({required this.roles, required this.center});

  final String roles;
  final bool center;

  @override
  Widget build(BuildContext context) {
    final style = context.text.headlineSmall?.copyWith(
      color: context.palette.primary,
    );
    final list = roles
        .split(',')
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();
    if (list.isEmpty) return const SizedBox.shrink();

    final align = center ? TextAlign.center : TextAlign.start;
    if (context.reduceMotion) {
      return Text(list.join(' · '), style: style, textAlign: align);
    }

    // Fixed height so the page below doesn't jump while typing.
    final lineH = (style?.fontSize ?? 24) * (style?.height ?? 1.2);
    return SizedBox(
      height: lineH * (context.isMobile ? 2 : 1) + 2,
      width: double.infinity,
      child: Align(
        alignment: center ? Alignment.topCenter : Alignment.topLeft,
        child: AnimatedTextKit(
          key: ValueKey(
            '$roles|${context.brightness}',
          ), // restart with new colors on theme change
          pause: const Duration(milliseconds: 1600),
          isRepeatingAnimation: list.length > 1,
          totalRepeatCount: 2,
          displayFullTextOnTap: true,
          animatedTexts: [
            for (final r in list)
              TypewriterAnimatedText(
                r,
                textStyle: style,
                textAlign: align,
                speed: const Duration(milliseconds: 70),
                cursor: '|',
              ),
          ],
        ),
      ),
    );
  }
}

/// Round photo inside a slowly turning gradient ring, a soft glow behind,
/// and the core stack floating around it. The hero is the only place with
/// endless motion; all of it stops with "reduce motion".
class _HeroPhoto extends StatefulWidget {
  const _HeroPhoto({
    required this.profile,
    required this.size,
    this.showBadges = true,
  });

  final Profile profile;
  final double size;
  final bool showBadges;

  @override
  State<_HeroPhoto> createState() => _HeroPhotoState();
}

class _HeroPhotoState extends State<_HeroPhoto>
    with SingleTickerProviderStateMixin {
  late final _c = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 14),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (context.reduceMotion) {
      _c.stop();
    } else if (!_c.isAnimating) {
      _c.repeat();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final s = widget.size;
    final box = s * 1.4;
    final name = widget.profile.name.trim();
    final initials = name
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .take(2)
        .map((w) => w[0].toUpperCase())
        .join();

    const spots = [
      Alignment(-1, -0.62),
      Alignment(1, -0.82),
      Alignment(-0.96, 0.7),
      Alignment(1, 0.5),
    ];
    final badges = widget.showBadges
        ? widget.profile.focus.take(spots.length).toList()
        : const <String>[];

    return SizedBox(
      width: box,
      height: box,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: s * 1.35,
            height: s * 1.35,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  p.primary.withValues(alpha: context.isDark ? 0.30 : 0.18),
                  p.accent.withValues(alpha: 0),
                ],
              ),
            ),
          ),
          RepaintBoundary(
            child: AnimatedBuilder(
              animation: _c,
              builder: (_, child) =>
                  Transform.rotate(angle: _c.value * 2 * math.pi, child: child),
              child: Container(
                width: s + 14,
                height: s + 14,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: SweepGradient(
                    colors: [
                      p.primary,
                      p.accent,
                      p.accent2,
                      p.primary.withValues(alpha: 0.15),
                      p.primary,
                    ],
                    stops: const [0, 0.3, 0.55, 0.8, 1],
                  ),
                ),
              ),
            ),
          ),
          Container(
                width: s + 4,
                height: s + 4,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: p.background,
                  boxShadow: AppShadows.cardHover(context.brightness),
                ),
                padding: const EdgeInsets.all(4),
                child: ClipOval(
                  child: SmartImage(
                    widget.profile.photoUrl,
                    semanticLabel: 'Photo of $name',
                    placeholder: Container(
                      color: p.surfaceVariant,
                      alignment: Alignment.center,
                      child: Text(
                        initials.isEmpty ? '?' : initials,
                        style: context.text.displayLarge?.copyWith(
                          color: p.primary,
                          fontSize: s * 0.3,
                        ),
                      ),
                    ),
                  ),
                ),
              )
              .animate()
              .fadeIn(duration: 500.ms)
              .scaleXY(
                begin: context.reduceMotion ? 1 : 0.85,
                end: 1,
                duration: 800.ms,
                curve: Curves.easeOutBack,
              ),
          for (final (i, label) in badges.indexed)
            Align(
              alignment: spots[i],
              child: _FloatingBadge(label: label, index: i),
            ),
        ],
      ),
    );
  }
}

class _FloatingBadge extends StatelessWidget {
  const _FloatingBadge({required this.label, required this.index});

  final String label;
  final int index;

  static const _icons = [
    Icons.phone_iphone_rounded,
    Icons.web_rounded,
    Icons.dashboard_customize_outlined,
    Icons.storage_rounded,
  ];

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final badge = Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: AppRadius.pillBorder,
        border: Border.all(color: p.border),
        boxShadow: AppShadows.cardHover(context.brightness),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(_icons[index % _icons.length], size: 16, color: p.primary),
          const SizedBox(width: AppSpacing.xs),
          Text(
            label,
            style: context.text.labelMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
    if (context.reduceMotion) return badge;
    return badge
        .animate(onPlay: (c) => c.repeat(reverse: true))
        .moveY(
          begin: 0,
          end: -8,
          duration: (2200 + index * 350).ms,
          curve: Curves.easeInOut,
        )
        // entrance: pop in one by one after the photo
        .animate(delay: (700 + index * 150).ms)
        .fadeIn(duration: 400.ms)
        .scaleXY(
          begin: 0.5,
          end: 1,
          duration: 600.ms,
          curve: Curves.easeOutBack,
        );
  }
}

class _HeroSkeleton extends StatelessWidget {
  const _HeroSkeleton();

  @override
  Widget build(BuildContext context) {
    final center = context.screenWidth < Breakpoints.tablet - 200;
    return Column(
      crossAxisAlignment: center
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.start,
      children: const [
        Skeleton(width: 120, height: 20),
        SizedBox(height: AppSpacing.md),
        Skeleton(width: 420, height: 56),
        SizedBox(height: AppSpacing.md),
        Skeleton(width: 260, height: 28),
        SizedBox(height: AppSpacing.lg),
        Skeleton(width: 520, height: 20),
        SizedBox(height: AppSpacing.xs),
        Skeleton(width: 380, height: 20),
        SizedBox(height: AppSpacing.xl),
        Skeleton(width: 300, height: 48, radius: AppRadius.pill),
      ],
    );
  }
}

class _ComingSoon extends StatelessWidget {
  const _ComingSoon();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text('Portfolio coming soon.', style: context.text.headlineMedium),
    );
  }
}

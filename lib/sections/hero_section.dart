import 'dart:math' as math;

import 'package:animated_text_kit/animated_text_kit.dart';
import 'package:flutter/material.dart';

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

    var i = 0;
    Widget line(Widget child) => Reveal(delay: 100 + (i++) * 100, child: child);

    final text = Column(
      crossAxisAlignment: wide
          ? CrossAxisAlignment.start
          : CrossAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        line(
          Text(
            "Hi, I'm",
            style: t.titleMedium?.copyWith(color: p.textSecondary),
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        line(GradientText(profile.name, style: t.displayLarge)),
        const SizedBox(height: AppSpacing.sm),
        line(_Roles(roles: profile.title, center: !wide)),
        const SizedBox(height: AppSpacing.lg),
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
            alignment: wide ? WrapAlignment.start : WrapAlignment.center,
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
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        line(SocialLinks(profile: profile, center: !wide)),
      ],
    );

    final photo = Reveal(
      child: _HeroPhoto(profile: profile, size: wide ? 340 : 220),
    );

    if (wide) {
      return Row(
        children: [
          Expanded(flex: 6, child: text),
          const SizedBox(width: AppSpacing.xxl),
          Expanded(flex: 5, child: Center(child: photo)),
        ],
      );
    }
    return Column(
      children: [
        photo,
        const SizedBox(height: AppSpacing.xl),
        text,
      ],
    );
  }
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
          key: ValueKey(roles),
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

/// Round photo with a soft gradient blob slowly circling behind it
/// (the only thing on the page that animates forever).
class _HeroPhoto extends StatefulWidget {
  const _HeroPhoto({required this.profile, required this.size});

  final Profile profile;
  final double size;

  @override
  State<_HeroPhoto> createState() => _HeroPhotoState();
}

class _HeroPhotoState extends State<_HeroPhoto>
    with SingleTickerProviderStateMixin {
  late final _c = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 16),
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
    final name = widget.profile.name.trim();
    final initials = name
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .take(2)
        .map((w) => w[0].toUpperCase())
        .join();

    Widget blob(Color color, double phase) => AnimatedBuilder(
      animation: _c,
      builder: (_, child) {
        final a = (_c.value + phase) * 2 * math.pi;
        return Transform.translate(
          offset: Offset(math.cos(a) * s * 0.08, math.sin(a) * s * 0.08),
          child: child,
        );
      },
      child: Container(
        width: s * 1.25,
        height: s * 1.25,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [
              color.withValues(alpha: context.isDark ? 0.35 : 0.28),
              color.withValues(alpha: 0),
            ],
          ),
        ),
      ),
    );

    return SizedBox(
      width: s * 1.3,
      height: s * 1.3,
      child: Stack(
        alignment: Alignment.center,
        children: [
          RepaintBoundary(child: blob(p.primary, 0)),
          RepaintBoundary(child: blob(p.accent, 0.5)),
          Container(
            width: s,
            height: s,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: p.border, width: 4),
              boxShadow: AppShadows.cardHover(context.brightness),
            ),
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
          ),
        ],
      ),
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

import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../theme/theme.dart';
import '../widgets/smart_image.dart';
import '../widgets/theme_toggle.dart';
import 'page_section.dart';

/// Floating top bar. Transparent at the top of the page; turns solid with
/// a border/shadow after 50 px of scroll. Active link is underlined.
/// On phones the links move into the end drawer (hamburger).
class NavBar extends StatelessWidget {
  const NavBar({
    super.key,
    required this.brand,
    required this.sections,
    required this.active,
    required this.scrolled,
    required this.onSelect,
    this.photoUrl = '',
    this.role = '',
  });

  final String brand;

  /// Profile photo shown as the brand avatar (initials when empty).
  final String photoUrl;

  /// Job title shown under the name, e.g. "Software Developer".
  final String role;

  /// Sections to show as links (empty sections are left out).
  final List<PageSection> sections;
  final ValueListenable<PageSection> active;
  final ValueListenable<bool> scrolled;
  final ValueChanged<PageSection> onSelect;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final mobile = context.screenWidth < Breakpoints.tablet - 200;

    final bar = ValueListenableBuilder<bool>(
      valueListenable: scrolled,
      builder: (context, solid, child) => ClipRect(
        // Frosted glass once the page scrolls under the bar.
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(
            sigmaX: solid ? 14 : 0,
            sigmaY: solid ? 14 : 0,
          ),
          child: AnimatedContainer(
            duration: AppMotion.themeSwitch,
            curve: AppMotion.hoverCurve,
            height: kNavHeight,
            decoration: BoxDecoration(
              color: solid
                  ? p.background.withValues(alpha: 0.78)
                  : p.background.withValues(alpha: 0),
              border: Border(
                bottom: BorderSide(
                  color: solid ? p.border : p.border.withValues(alpha: 0),
                ),
              ),
              boxShadow: solid ? AppShadows.card(context.brightness) : const [],
            ),
            child: child,
          ),
        ),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: context.isMobile
              ? AppSpacing.gutterMobile
              : AppSpacing.gutterDesktop,
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppSpacing.maxContentWidth,
            ),
            child: Row(
              children: [
                Flexible(
                  child: _Brand(
                    brand,
                    photoUrl: photoUrl,
                    role: role,
                    onTap: () => onSelect(PageSection.home),
                  ),
                ),
                const Spacer(),
                if (!mobile)
                  ValueListenableBuilder<PageSection>(
                    valueListenable: active,
                    builder: (_, current, _) => Row(
                      children: [
                        for (final s in sections)
                          if (s != PageSection.home)
                            _NavLink(
                              label: s.label,
                              active: s == current,
                              onTap: () => onSelect(s),
                            ),
                      ],
                    ),
                  ),
                const SizedBox(width: AppSpacing.xs),
                const ThemeToggle(),
                if (mobile)
                  Builder(
                    builder: (context) => IconButton(
                      tooltip: 'Menu',
                      icon: const Icon(Icons.menu),
                      onPressed: () => Scaffold.of(context).openEndDrawer(),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );

    if (context.reduceMotion) return bar;
    return bar
        .animate()
        .fadeIn(duration: AppMotion.entrance)
        .slideY(
          begin: -0.3,
          end: 0,
          duration: AppMotion.entrance,
          curve: AppMotion.entranceCurve,
        );
  }
}

class _Brand extends StatelessWidget {
  const _Brand(
    this.name, {
    required this.photoUrl,
    required this.role,
    required this.onTap,
  });

  final String name;
  final String photoUrl;
  final String role;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final parts = name.trim().split(RegExp(r'\s+')).where((s) => s.isNotEmpty);
    final initials = parts.take(2).map((s) => s[0].toUpperCase()).join();
    return Semantics(
      button: true,
      label: '$name, $role, back to top',
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.pillBorder,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            vertical: AppSpacing.xxs,
            horizontal: AppSpacing.xxs,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Photo in a gradient ring (initials until it loads).
              Container(
                width: context.isMobile ? 46 : 54,
                height: context.isMobile ? 46 : 54,
                padding: const EdgeInsets.all(2.5),
                decoration: BoxDecoration(
                  gradient: p.brandGradient,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: p.primary.withValues(alpha: 0.30),
                      blurRadius: 16,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Container(
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    color: p.background,
                    shape: BoxShape.circle,
                  ),
                  child: ClipOval(
                    // Zoom towards the face: the photo is a head-and-
                    // shoulders shot.
                    child: Transform.scale(
                      scale: 1.45,
                      alignment: const Alignment(0, -0.45),
                      child: SmartImage(
                        photoUrl,
                        semanticLabel: null,
                        placeholder: Container(
                          alignment: Alignment.center,
                          decoration: BoxDecoration(gradient: p.brandGradient),
                          child: Text(
                            initials.isEmpty ? 'P' : initials,
                            style: context.text.labelMedium?.copyWith(
                              color: p.onPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              // Phones: photo only (the name is in the hero right below).
              if (!context.isMobile) ...[
                const SizedBox(width: AppSpacing.sm),
                Flexible(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.text.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          height: 1.15,
                        ),
                      ),
                      if (role.isNotEmpty) ...[
                        const SizedBox(height: 3),
                        // Small caps line in the brand gradient, with a dot.
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 6,
                              height: 6,
                              decoration: BoxDecoration(
                                gradient: p.brandGradient,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerLeft,
                                child: GradientText(
                                  role.toUpperCase(),
                                  style: context.text.labelSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 1.4,
                                    fontSize: 10.5,
                                    height: 1.1,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _NavLink extends StatefulWidget {
  const _NavLink({
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  State<_NavLink> createState() => _NavLinkState();
}

class _NavLinkState extends State<_NavLink> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final highlighted = widget.active || _hover;
    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: Semantics(
        selected: widget.active,
        child: TextButton(
          onPressed: widget.onTap,
          style: TextButton.styleFrom(
            foregroundColor: highlighted ? p.primary : p.textPrimary,
            overlayColor: Colors.transparent,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(widget.label),
              const SizedBox(height: AppSpacing.xxs),
              AnimatedContainer(
                duration: AppMotion.hover,
                curve: AppMotion.hoverCurve,
                height: 2,
                width: widget.active ? 20 : (_hover ? 10 : 0),
                decoration: BoxDecoration(
                  color: p.primary,
                  borderRadius: AppRadius.pillBorder,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Mobile menu (end drawer).
class NavDrawer extends StatelessWidget {
  const NavDrawer({
    super.key,
    required this.active,
    required this.sections,
    required this.onSelect,
  });

  final PageSection active;
  final List<PageSection> sections;
  final ValueChanged<PageSection> onSelect;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Drawer(
      backgroundColor: p.background,
      shape: const RoundedRectangleBorder(),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const ThemeToggle(),
                  const Spacer(),
                  IconButton(
                    tooltip: 'Close menu',
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              for (final s in sections)
                ListTile(
                  title: Text(
                    s.label,
                    style: context.text.titleMedium?.copyWith(
                      color: s == active ? p.primary : p.textPrimary,
                    ),
                  ),
                  selected: s == active,
                  shape: RoundedRectangleBorder(
                    borderRadius: AppRadius.cardBorder,
                  ),
                  selectedTileColor: p.surfaceVariant,
                  onTap: () {
                    Navigator.of(context).pop();
                    onSelect(s);
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }
}

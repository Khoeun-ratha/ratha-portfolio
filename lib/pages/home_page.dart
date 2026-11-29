import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../models/models.dart';
import '../sections/about_section.dart';
import '../sections/contact_section.dart';
import '../sections/experience_section.dart';
import '../sections/footer.dart';
import '../sections/hero_section.dart';
import '../sections/nav_bar.dart';
import '../sections/page_section.dart';
import '../sections/projects_section.dart';
import '../sections/skills_section.dart';
import '../services/firestore_service.dart';
import '../services/portfolio_repository.dart';
import '../theme/theme.dart';

/// One-page portfolio: Nav -> Hero -> About -> Skills -> Projects ->
/// Experience -> Contact -> Footer.
class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.repository});

  final PortfolioRepository repository;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _scroll = ScrollController();
  final _keys = {for (final s in PageSection.values) s: GlobalKey()};
  final _active = ValueNotifier(PageSection.home);
  final _scrolled = ValueNotifier(false);
  final _progress = ValueNotifier(0.0); // 0..1 scroll progress
  final _showTop = ValueNotifier(false); // back-to-top button

  /// Sections with no content (e.g. no experience yet) are hidden from
  /// the page and the nav.
  final _hidden = ValueNotifier<Set<PageSection>>({});

  PortfolioRepository get repo => widget.repository;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
    repo.experience().then((items) {
      if (mounted && items.isEmpty) {
        _hidden.value = {..._hidden.value, PageSection.experience};
      }
    }, onError: (_) {});
  }

  @override
  void dispose() {
    _scroll.dispose();
    _active.dispose();
    _scrolled.dispose();
    _progress.dispose();
    _showTop.dispose();
    _hidden.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scroll.hasClients) return;
    final pos = _scroll.position;
    _scrolled.value = pos.pixels > 50;
    _showTop.value = pos.pixels > 700;
    _progress.value = pos.maxScrollExtent <= 0
        ? 0
        : (pos.pixels / pos.maxScrollExtent).clamp(0.0, 1.0);

    // At the very bottom, the last section is active even if it is short.
    if (pos.pixels >= pos.maxScrollExtent - 4) {
      _active.value = PageSection.values.last;
      return;
    }
    // Otherwise: the last section whose top has passed under the nav bar.
    var current = PageSection.home;
    for (final s in PageSection.values) {
      final box = _keys[s]!.currentContext?.findRenderObject() as RenderBox?;
      if (box == null || !box.attached) continue;
      final top = box.localToGlobal(Offset.zero).dy;
      if (top <= kNavHeight + 120) current = s;
    }
    _active.value = current;
  }

  Future<void> _goTo(PageSection s) async {
    final ctx = _keys[s]!.currentContext;
    if (ctx == null) return;
    await Scrollable.ensureVisible(
      ctx,
      duration: context.reduceMotion
          ? Duration.zero
          : const Duration(milliseconds: 700),
      curve: Curves.easeInOutCubic,
    );
  }

  List<PageSection> get _visibleSections => [
    for (final s in PageSection.values)
      if (!_hidden.value.contains(s)) s,
  ];

  Widget _keyed(PageSection s, Widget child) =>
      KeyedSubtree(key: _keys[s], child: child);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      endDrawer: ListenableBuilder(
        listenable: Listenable.merge([_active, _hidden]),
        builder: (_, _) => NavDrawer(
          active: _active.value,
          sections: _visibleSections,
          onSelect: _goTo,
        ),
      ),
      body: Stack(
        children: [
          Scrollbar(
            controller: _scroll,
            child: SingleChildScrollView(
              controller: _scroll,
              child: Column(
                children: [
                  _keyed(
                    PageSection.home,
                    HeroSection(
                      repository: repo,
                      onViewProjects: () => _goTo(PageSection.projects),
                      onContact: () => _goTo(PageSection.contact),
                    ),
                  ),
                  _keyed(
                    PageSection.about,
                    AboutSection(
                      repository: repo,
                      onContact: () => _goTo(PageSection.contact),
                    ),
                  ),
                  _keyed(PageSection.skills, SkillsSection(repository: repo)),
                  _keyed(
                    PageSection.projects,
                    ProjectsSection(repository: repo),
                  ),
                  ValueListenableBuilder<Set<PageSection>>(
                    valueListenable: _hidden,
                    builder: (_, hidden, _) =>
                        hidden.contains(PageSection.experience)
                        ? const SizedBox.shrink()
                        : _keyed(
                            PageSection.experience,
                            ExperienceSection(repository: repo),
                          ),
                  ),
                  _keyed(PageSection.contact, ContactSection(repository: repo)),
                  Footer(
                    repository: repo,
                    onBackToTop: () => _goTo(PageSection.home),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: FutureBuilder<Profile?>(
              future: repo.profile(),
              builder: (_, snap) => ValueListenableBuilder<Set<PageSection>>(
                valueListenable: _hidden,
                builder: (_, _, _) => NavBar(
                  brand: snap.data?.name ?? '',
                  photoUrl: snap.data?.photoUrl ?? '',
                  role: (snap.data?.title ?? '').split(',').first.trim(),
                  sections: _visibleSections,
                  active: _active,
                  scrolled: _scrolled,
                  onSelect: _goTo,
                ),
              ),
            ),
          ),
          // Scroll progress line along the top edge.
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 3,
            child: IgnorePointer(
              child: ValueListenableBuilder<double>(
                valueListenable: _progress,
                builder: (context, v, _) => Align(
                  alignment: Alignment.centerLeft,
                  child: FractionallySizedBox(
                    widthFactor: v,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: context.palette.brandGradient,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          // Back-to-top button, springs in after scrolling down.
          Positioned(
            right: AppSpacing.lg,
            bottom: AppSpacing.lg,
            child: ValueListenableBuilder<bool>(
              valueListenable: _showTop,
              builder: (context, show, _) => AnimatedScale(
                scale: show ? 1 : 0,
                duration: AppMotion.entrance,
                curve: show ? Curves.easeOutBack : Curves.easeInCubic,
                child: IconButton.filled(
                  tooltip: 'Back to top',
                  onPressed: show ? () => _goTo(PageSection.home) : null,
                  style: IconButton.styleFrom(
                    backgroundColor: context.palette.primary,
                    foregroundColor: context.palette.onPrimary,
                    fixedSize: const Size(48, 48),
                    elevation: 4,
                  ),
                  icon: const Icon(Icons.arrow_upward_rounded),
                ),
              ),
            ),
          ),
          if (sampleAllowed)
            Positioned(
              left: AppSpacing.md,
              right: AppSpacing.md,
              bottom: AppSpacing.md,
              child: _SampleBanner(repo.usingSample),
            ),
        ],
      ),
    );
  }
}

/// Debug-only notice while sample content is on screen.
class _SampleBanner extends StatefulWidget {
  const _SampleBanner(this.usingSample);

  final ValueListenable<bool> usingSample;

  @override
  State<_SampleBanner> createState() => _SampleBannerState();
}

class _SampleBannerState extends State<_SampleBanner> {
  bool _dismissed = false;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return ValueListenableBuilder<bool>(
      valueListenable: widget.usingSample,
      builder: (context, sample, _) {
        if (!sample || _dismissed) return const SizedBox.shrink();
        return Center(
          child: Material(
            color: p.textPrimary,
            borderRadius: AppRadius.cardBorder,
            elevation: 4,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.xs,
                AppSpacing.xs,
                AppSpacing.xs,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.info_outline, size: 18, color: p.background),
                  const SizedBox(width: AppSpacing.sm),
                  Flexible(
                    child: Text(
                      'Sample content (debug only): Firestore is empty or '
                      'locked. See Steps 5 and 8 in noted.txt.',
                      style: context.text.bodySmall?.copyWith(
                        color: p.background,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Dismiss',
                    onPressed: () => setState(() => _dismissed = true),
                    icon: Icon(Icons.close, size: 18, color: p.background),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

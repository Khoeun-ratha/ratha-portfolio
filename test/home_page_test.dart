import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio/data/sample_content.dart';
import 'package:portfolio/models/models.dart';
import 'package:portfolio/pages/home_page.dart';
import 'package:portfolio/sections/projects_section.dart';
import 'package:portfolio/sections/skills_section.dart';
import 'package:portfolio/services/portfolio_repository.dart';
import 'package:portfolio/theme/theme.dart';
import 'package:portfolio/utils/contact_channels.dart';
import 'package:portfolio/utils/links.dart';
import 'package:portfolio/widgets/tech_icon.dart';
import 'package:visibility_detector/visibility_detector.dart';

import 'fake_repo.dart';

Widget app(PortfolioRepository repo, {bool dark = false}) => MaterialApp(
  theme: dark ? AppTheme.dark() : AppTheme.light(),
  home: HomePage(repository: repo),
);

Future<void> setSize(WidgetTester tester, Size size) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

/// Let futures, entrance animations and typing settle without waiting for
/// the endless hero background.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 30; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  setUpAll(() {
    AppTypography.useGoogleFonts = false;
    VisibilityDetectorController.instance.updateInterval = Duration.zero;
  });

  for (final (name, size) in [
    ('phone', const Size(375, 800)),
    ('tablet', const Size(800, 1000)),
    ('desktop', const Size(1440, 900)),
  ]) {
    for (final dark in [false, true]) {
      testWidgets(
        'renders without overflow: $name ${dark ? 'dark' : 'light'}',
        (tester) async {
          await setSize(tester, size);
          await tester.pumpWidget(app(FakeRepo(), dark: dark));
          await settle(tester);

          expect(tester.takeException(), isNull);
          expect(find.text("Hi, I'm"), findsOneWidget);
          expect(find.text('Sample project one'), findsOneWidget);

          // Scroll through the whole page so every section lays out.
          await tester.drag(
            find.byType(SingleChildScrollView),
            const Offset(0, -6000),
          );
          await settle(tester);
          expect(tester.takeException(), isNull);
          expect(find.text('Back to top'), findsOneWidget);

          await tester.pumpWidget(const SizedBox()); // dispose timers
        },
      );
    }
  }

  testWidgets('nav link scrolls to section; card opens details', (
    tester,
  ) async {
    await setSize(tester, const Size(1440, 900));
    await tester.pumpWidget(app(FakeRepo()));
    await settle(tester);

    await tester.tap(find.widgetWithText(TextButton, 'Projects'));
    await settle(tester);
    expect(find.text('Sample project one'), findsOneWidget);

    await tester.tap(find.text('Sample project one'));
    await settle(tester);
    expect(find.byType(Dialog), findsOneWidget);
    await tester.tap(find.byTooltip('Close'));
    await settle(tester);
    expect(find.byType(Dialog), findsNothing);

    await tester.pumpWidget(const SizedBox());
  });

  for (final wide in [false, true]) {
    testWidgets('details dialog shows the project logo (wide: $wide)', (
      tester,
    ) async {
      await setSize(tester, const Size(375, 800));
      const project = Project(
        id: 'x',
        title: 'A rather long project title for a phone',
        summary: 'Summary',
        description: 'Description',
        techStack: ['Flutter'],
        imageUrl: '',
        liveUrl: '',
        githubUrl: '',
        order: 0,
        featured: true,
        logoIcon: 'shield',
        colors: ['#1E3A8A', '#0F172A'],
        category: 'Government',
      );
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () => showProjectDetails(
                context,
                wide
                    ? Project.fromMap('x', {
                        ...project.toMap(),
                        'logoWide': true,
                      })
                    : project,
              ),
              child: const Text('open'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await settle(tester);
      expect(find.byType(ProjectCover), findsOneWidget);
      expect(find.text('GOVERNMENT'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  for (final size in [const Size(375, 800), const Size(1440, 900)]) {
    testWidgets('details dialog: web + mobile panels (${size.width})', (
      tester,
    ) async {
      await setSize(tester, size);
      final project = Project.fromMap('m', {
        'title': 'Crime Tip',
        'summary': 'Summary',
        'description': 'What it is: a site.\n\nMobile app: a Flutter app.\n\nI worked on it.',
        'techStack': ['Angular', 'TypeScript'],
        'mobileTech': ['Flutter', 'Dart'],
        'liveUrl': 'https://crimetip.police.gov.kh/',
        'appStoreUrl': 'https://apps.apple.com/app/id1',
        'playStoreUrl': 'https://play.google.com/store/apps/details?id=x',
        'colors': ['#1E3A8A'],
        'logoIcon': 'shield',
      });
      expect(project.platforms, ['Web', 'Android', 'iOS']);
      expect(project.allTech, ['Flutter', 'Dart', 'Angular', 'TypeScript']);
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark(),
          home: Scaffold(
            body: Builder(
              builder: (context) => Column(
                children: [
                  SizedBox(
                    width: 360,
                    height: 520,
                    child: ProjectCard(project: project),
                  ),
                  TextButton(
                    onPressed: () => showProjectDetails(context, project),
                    child: const Text('open'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await settle(tester);
      expect(find.text('Web + Mobile'), findsOneWidget);
      await tester.tap(find.text('open'));
      await settle(tester);
      expect(find.text('Web app'), findsOneWidget);
      expect(find.text('Mobile app'), findsOneWidget);
      expect(find.text('App Store'), findsOneWidget);
      expect(find.text('Google Play'), findsOneWidget);
      expect(find.text('A Flutter app.'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    });
  }

  testWidgets('phone menu opens the drawer', (tester) async {
    await setSize(tester, const Size(375, 800));
    await tester.pumpWidget(app(FakeRepo()));
    await settle(tester);
    await tester.tap(find.byTooltip('Menu'));
    await settle(tester);
    expect(find.byType(Drawer), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('failed reads show Retry', (tester) async {
    await setSize(tester, const Size(1440, 900));
    await tester.pumpWidget(app(FakeRepo(fail: true)));
    await settle(tester);
    expect(find.text('Retry'), findsWidgets);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('empty experience hides the section and its nav link', (
    tester,
  ) async {
    await setSize(tester, const Size(1440, 900));
    await tester.pumpWidget(app(FakeRepo(noExperience: true)));
    await settle(tester);
    expect(find.widgetWithText(TextButton, 'Experience'), findsNothing);
    expect(find.widgetWithText(TextButton, 'Projects'), findsOneWidget);
    expect(find.text('Experience & education'), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('shows stats, at-a-glance facts and full experience', (
    tester,
  ) async {
    await setSize(tester, const Size(1440, 900));
    await tester.pumpWidget(app(FakeRepo()));
    await settle(tester);
    expect(find.text('Open to new opportunities'), findsOneWidget);
    expect(find.text('Live production projects'), findsOneWidget);
    expect(find.text('At a glance'), findsOneWidget);
    expect(find.text('Software Developer'), findsWidgets);
    await tester.drag(
      find.byType(SingleChildScrollView),
      const Offset(0, -3500),
    );
    await settle(tester);
    expect(find.text('WHAT I DO'), findsOneWidget);
    expect(find.text('Sample product'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('stats count up and back-to-top appears after scrolling', (
    tester,
  ) async {
    await setSize(tester, const Size(1440, 900));
    await tester.pumpWidget(app(FakeRepo()));
    await settle(tester);
    expect(find.text('5+'), findsOneWidget); // counted up to the target
    expect(find.text('30+'), findsOneWidget);
    expect(find.byTooltip('Back to top'), findsOneWidget);
    final before = tester.widget<AnimatedScale>(
      find
          .ancestor(
            of: find.byTooltip('Back to top'),
            matching: find.byType(AnimatedScale),
          )
          .first,
    );
    expect(before.scale, 0);
    await tester.drag(
      find.byType(SingleChildScrollView),
      const Offset(0, -2000),
    );
    await settle(tester);
    final after = tester.widget<AnimatedScale>(
      find
          .ancestor(
            of: find.byTooltip('Back to top'),
            matching: find.byType(AnimatedScale),
          )
          .first,
    );
    expect(after.scale, 1);
    await tester.pumpWidget(const SizedBox());
  });

  group('helpers', () {
    test('formatMonth', () {
      expect(formatMonth('2024-01'), 'Jan 2024');
      expect(formatMonth(''), 'Present');
      expect(formatMonth('2024'), '2024');
    });

    test('linkUri', () {
      expect(linkUri('you@x.com').toString(), 'mailto:you@x.com');
      expect(
        linkUri('https://github.com/a').toString(),
        'https://github.com/a',
      );
      expect(linkUri(''), isNull);
      expect(linkUri('TODO https://x'), isNull);
    });

    test('contact channels: order, display text and links', () {
      final p = Profile.fromMap({
        'phone': '+855 87 407 079',
        'telegram': '@khoeunratha26',
        'linkedin': 'https://www.linkedin.com/in/ratha-khoeun-87370431b',
        'facebook': 'https://web.facebook.com/khoeun.ratha.26',
        'github': 'https://github.com/Khoeun-ratha',
      });
      final c = ContactChannel.of(p);
      expect(c.map((e) => e.label), [
        'Phone',
        'Telegram',
        'LinkedIn',
        'Facebook',
        'GitHub',
      ]);
      expect(c[0].url, 'tel:+85587407079');
      expect(c[1].display, '@khoeunratha26');
      expect(c[1].url, 'https://t.me/khoeunratha26');
      expect(c[2].icon, TechLogos.linkedin);
      expect(c[3].display, 'facebook.com/khoeun.ratha.26');
      expect(c[1].subtitle, isNot(contains('t.me')));
      expect(c[0].action, 'Call');
      expect(ContactChannel.telegramUser('https://t.me/abc'), 'abc');
      expect(ContactChannel.of(Profile.fromMap({})), isEmpty);
      expect(linkUri(c[0].url).toString(), 'tel:+85587407079');
    });

    test('skills grouped in order', () {
      final g = SkillsSection.group(SampleContent.skills);
      expect(g.keys.toList(), ['Languages', 'Frameworks', 'Tools']);
    });

    test('tech names map to the right logos', () {
      expect(TechIcon.of('Flutter').icon, TechLogos.flutter);
      expect(TechIcon.of('Vue 3 + Pinia').icon, TechLogos.vuedotjs);
      expect(TechIcon.of('Pinia').icon, TechLogos.pinia);
      expect(TechIcon.of('Node.js').icon, TechLogos.nodedotjs);
      expect(TechIcon.of('JavaScript').icon, TechLogos.javascript);
      expect(TechIcon.of('Tailwind CSS').icon, TechLogos.tailwindcss);
      expect(TechIcon.of('HTML & CSS').icon, TechLogos.html5);
      expect(TechIcon.of('Git & GitHub').icon, TechLogos.github);
      expect(TechIcon.of('Git').icon, TechLogos.git);
      expect(TechIcon.of('Google Play Releases').icon, TechLogos.googleplay);
      expect(TechIcon.of('Google Maps API').icon, TechLogos.googlemaps);
      expect(TechIcon.of('Cloud Firestore').icon, TechLogos.firebase);
      expect(TechIcon.of('RESTful APIs').brand, isNull);
      expect(TechIcon.of('Something new').icon, TechIcon.fallback.icon);
    });

    test('dark brand logos stay visible on dark cards', () {
      const darkSurface = Color(0xFF0D1322);
      const text = Color(0xFFE8EDF7);
      final c = TechIcon.of('GitHub').colorOn(darkSurface, text, text);
      final l1 = c.computeLuminance(), l2 = darkSurface.computeLuminance();
      expect((l1 + 0.05) / (l2 + 0.05), greaterThanOrEqualTo(3.5));
    });

    test('project covers: hex colors and when to show them', () {
      expect(ProjectCover.parseHex('#1E3A8A'), const Color(0xFF1E3A8A));
      expect(ProjectCover.parseHex('nope'), isNull);
      const plain = Project(
        id: 'a',
        title: 'A',
        summary: '',
        description: '',
        techStack: [],
        imageUrl: 'x.png',
        liveUrl: '',
        githubUrl: '',
        order: 1,
        featured: false,
      );
      expect(plain.hasCover, isFalse);
      const branded = Project(
        id: 'b',
        title: 'B',
        summary: '',
        description: '',
        techStack: [],
        imageUrl: '',
        liveUrl: '',
        githubUrl: '',
        order: 1,
        featured: false,
        logoIcon: 'leaf',
        colors: ['#65A30D'],
      );
      expect(branded.hasCover, isTrue);
      expect(Project.fromMap('b', branded.toMap()).colors, ['#65A30D']);
    });

    test('featured projects first', () {
      final p = [SampleContent.projects[1], SampleContent.projects[0]];
      expect(ProjectsSection.sorted(p).first.featured, isTrue);
    });
  });
}

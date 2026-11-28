import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio/data/sample_content.dart';
import 'package:portfolio/models/models.dart';
import 'package:portfolio/pages/home_page.dart';
import 'package:portfolio/sections/projects_section.dart';
import 'package:portfolio/sections/skills_section.dart';
import 'package:portfolio/services/portfolio_repository.dart';
import 'package:portfolio/theme/theme.dart';
import 'package:portfolio/utils/links.dart';
import 'package:portfolio/widgets/tech_icon.dart';
import 'package:simple_icons/simple_icons.dart';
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

    test('skills grouped in order', () {
      final g = SkillsSection.group(SampleContent.skills);
      expect(g.keys.toList(), ['Languages', 'Frameworks', 'Tools']);
    });

    test('tech names map to the right logos', () {
      expect(TechIcon.of('Flutter').icon, SimpleIcons.flutter);
      expect(TechIcon.of('Vue 3 + Pinia').icon, SimpleIcons.vuedotjs);
      expect(TechIcon.of('Pinia').icon, SimpleIcons.pinia);
      expect(TechIcon.of('Node.js').icon, SimpleIcons.nodedotjs);
      expect(TechIcon.of('JavaScript').icon, SimpleIcons.javascript);
      expect(TechIcon.of('Tailwind CSS').icon, SimpleIcons.tailwindcss);
      expect(TechIcon.of('HTML & CSS').icon, SimpleIcons.html5);
      expect(TechIcon.of('Git & GitHub').icon, SimpleIcons.github);
      expect(TechIcon.of('Git').icon, SimpleIcons.git);
      expect(TechIcon.of('Google Play Releases').icon, SimpleIcons.googleplay);
      expect(TechIcon.of('Google Maps API').icon, SimpleIcons.googlemaps);
      expect(TechIcon.of('Cloud Firestore').icon, SimpleIcons.firebase);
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

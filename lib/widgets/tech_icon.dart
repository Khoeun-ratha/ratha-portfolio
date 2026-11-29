import 'package:flutter/material.dart';

import '../theme/theme.dart';

/// Brand logos used on the site, from Simple Icons (CC0), subset into
/// assets/fonts/TechLogos.ttf so visitors download ~9 KB instead of the
/// full 1.3 MB font. To add a logo: add its codepoint in
/// scripts/make_logo_font.py, re-run it, then add it here.
abstract final class TechLogos {
  static const IconData flutter = IconData(0xedf4, fontFamily: 'TechLogos');
  static const IconData dart = IconData(0xecba, fontFamily: 'TechLogos');
  static const IconData typescript = IconData(0xf62a, fontFamily: 'TechLogos');
  static const IconData nodedotjs = IconData(0xf1db, fontFamily: 'TechLogos');
  static const IconData javascript = IconData(0xefc1, fontFamily: 'TechLogos');
  static const IconData jquery = IconData(0xefde, fontFamily: 'TechLogos');
  static const IconData php = IconData(0xf2ba, fontFamily: 'TechLogos');
  static const IconData openjdk = IconData(0xf239, fontFamily: 'TechLogos');
  static const IconData python = IconData(0xf35c, fontFamily: 'TechLogos');
  static const IconData tailwindcss = IconData(0xf56e, fontFamily: 'TechLogos');
  static const IconData html5 = IconData(0xef48, fontFamily: 'TechLogos');
  static const IconData css = IconData(0xeca0, fontFamily: 'TechLogos');
  static const IconData angular = IconData(0xea81, fontFamily: 'TechLogos');
  static const IconData pinia = IconData(0xf2ce, fontFamily: 'TechLogos');
  static const IconData vuedotjs = IconData(0xf6b2, fontFamily: 'TechLogos');
  static const IconData laravel = IconData(0xf05a, fontFamily: 'TechLogos');
  static const IconData fastapi = IconData(0xedb8, fontFamily: 'TechLogos');
  static const IconData bootstrap = IconData(0xeb85, fontFamily: 'TechLogos');
  static const IconData mysql = IconData(0xf18e, fontFamily: 'TechLogos');
  static const IconData firebase = IconData(0xedd7, fontFamily: 'TechLogos');
  static const IconData googleplay = IconData(0xeeb3, fontFamily: 'TechLogos');
  static const IconData googlemaps = IconData(0xeeab, fontFamily: 'TechLogos');
  static const IconData vite = IconData(0xf697, fontFamily: 'TechLogos');
  static const IconData docker = IconData(0xed16, fontFamily: 'TechLogos');
  static const IconData github = IconData(0xee5e, fontFamily: 'TechLogos');
  static const IconData git = IconData(0xee55, fontFamily: 'TechLogos');
  static const IconData getx = IconData(0xee4d, fontFamily: 'TechLogos');
  static const IconData facebook = IconData(0xeda7, fontFamily: 'TechLogos');
  static const IconData telegram = IconData(0xf58e, fontFamily: 'TechLogos');
  static const IconData android = IconData(0xea7e, fontFamily: 'TechLogos');
  static const IconData apple = IconData(0xeac3, fontFamily: 'TechLogos');
  static const IconData appstore = IconData(0xeabe, fontFamily: 'TechLogos');

  /// Drawn in scripts/make_logo_font.py (not in Simple Icons).
  static const IconData linkedin = IconData(0xe000, fontFamily: 'TechLogos');
}

/// Official brand colors (Simple Icons).
abstract final class TechColors {
  static const Color flutter = Color(0xff02569b);
  static const Color dart = Color(0xff0175c2);
  static const Color typescript = Color(0xff3178c6);
  static const Color nodedotjs = Color(0xff5fa04e);
  static const Color javascript = Color(0xfff7df1e);
  static const Color jquery = Color(0xff0769ad);
  static const Color php = Color(0xff777bb4);
  static const Color openjdk = Color(0xff000000);
  static const Color python = Color(0xff3776ab);
  static const Color tailwindcss = Color(0xff06b6d4);
  static const Color html5 = Color(0xffe34f26);
  static const Color css = Color(0xff663399);
  static const Color angular = Color(0xff0f0f11);
  static const Color pinia = Color(0xffffd859);
  static const Color vuedotjs = Color(0xff4fc08d);
  static const Color laravel = Color(0xffff2d20);
  static const Color fastapi = Color(0xff009688);
  static const Color bootstrap = Color(0xff7952b3);
  static const Color mysql = Color(0xff4479a1);
  static const Color firebase = Color(0xffdd2c00);
  static const Color googleplay = Color(0xff414141);
  static const Color googlemaps = Color(0xff4285f4);
  static const Color vite = Color(0xff9135ff);
  static const Color docker = Color(0xff2496ed);
  static const Color github = Color(0xff181717);
  static const Color git = Color(0xfff03c2e);
  static const Color getx = Color(0xff8a2be2);
  static const Color facebook = Color(0xff0866ff);
  static const Color telegram = Color(0xff26a5e4);
  static const Color android = Color(0xff34a853);
  static const Color apple = Color(0xff000000);
  static const Color appstore = Color(0xff0d96f6);
  static const Color linkedin = Color(0xff0a66c2);
}

/// Logo + brand color for a technology name ("Vue 3 + Pinia", "Node.js",
/// "Git & GitHub"...). Brand logos come from Simple Icons; practices and
/// generic items get a matching Material outline icon in the primary color.
class TechIcon {
  const TechIcon(this.icon, this.brand);

  final IconData icon;

  /// Brand color, or null for generic icons (use primary).
  final Color? brand;

  static String _norm(String s) =>
      s.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');

  /// Order matters: more specific names first.
  static final List<(bool Function(String n), TechIcon)> _rules = [
    (
      (n) => n.contains('flutter'),
      const TechIcon(TechLogos.flutter, TechColors.flutter),
    ),
    (
      (n) => n == 'dart' || n.startsWith('dart'),
      const TechIcon(TechLogos.dart, TechColors.dart),
    ),
    (
      (n) => n.contains('typescript'),
      const TechIcon(TechLogos.typescript, TechColors.typescript),
    ),
    (
      (n) => n.contains('node'),
      const TechIcon(TechLogos.nodedotjs, TechColors.nodedotjs),
    ),
    (
      (n) => n.contains('javascript'),
      const TechIcon(TechLogos.javascript, TechColors.javascript),
    ),
    (
      (n) => n.contains('jquery'),
      const TechIcon(TechLogos.jquery, TechColors.jquery),
    ),
    ((n) => n == 'php', const TechIcon(TechLogos.php, TechColors.php)),
    ((n) => n == 'java', const TechIcon(TechLogos.openjdk, TechColors.openjdk)),
    (
      (n) => n.contains('python'),
      const TechIcon(TechLogos.python, TechColors.python),
    ),
    (
      (n) => n.contains('tailwind'),
      const TechIcon(TechLogos.tailwindcss, TechColors.tailwindcss),
    ),
    (
      (n) => n.contains('html'),
      const TechIcon(TechLogos.html5, TechColors.html5),
    ),
    ((n) => n == 'css', const TechIcon(TechLogos.css, TechColors.css)),
    (
      (n) => n.contains('angular'),
      const TechIcon(TechLogos.angular, TechColors.angular),
    ),
    ((n) => n == 'pinia', const TechIcon(TechLogos.pinia, TechColors.pinia)),
    (
      (n) => n.contains('vue'),
      const TechIcon(TechLogos.vuedotjs, TechColors.vuedotjs),
    ),
    (
      (n) => n.contains('laravel'),
      const TechIcon(TechLogos.laravel, TechColors.laravel),
    ),
    (
      (n) => n.contains('fastapi'),
      const TechIcon(TechLogos.fastapi, TechColors.fastapi),
    ),
    (
      (n) => n.contains('bootstrap'),
      const TechIcon(TechLogos.bootstrap, TechColors.bootstrap),
    ),
    (
      (n) => n.contains('mysql'),
      const TechIcon(TechLogos.mysql, TechColors.mysql),
    ),
    (
      (n) =>
          n.contains('firebase') ||
          n.contains('firestore') ||
          n.contains('cloudfunctions'),
      const TechIcon(TechLogos.firebase, TechColors.firebase),
    ),
    (
      (n) => n.contains('googleplay'),
      const TechIcon(TechLogos.googleplay, TechColors.googleplay),
    ),
    (
      (n) => n.contains('googlemaps'),
      const TechIcon(TechLogos.googlemaps, TechColors.googlemaps),
    ),
    ((n) => n == 'vite', const TechIcon(TechLogos.vite, TechColors.vite)),
    (
      (n) => n.contains('docker'),
      const TechIcon(TechLogos.docker, TechColors.docker),
    ),
    (
      (n) => n.contains('github'),
      const TechIcon(TechLogos.github, TechColors.github),
    ),
    ((n) => n == 'git', const TechIcon(TechLogos.git, TechColors.git)),
    (
      (n) => n.contains('getx'),
      const TechIcon(TechLogos.getx, TechColors.getx),
    ),
    (
      (n) => n == 'provider' || n == 'riverpod',
      const TechIcon(Icons.account_tree_outlined, null),
    ),
    (
      (n) => n == 'sql' || n.contains('sqlite') || n.contains('database'),
      const TechIcon(Icons.storage_rounded, null),
    ),
    (
      (n) => n.contains('rest') || n.contains('api'),
      const TechIcon(Icons.api_rounded, null),
    ),
    (
      (n) => n.contains('cleanarchitecture'),
      const TechIcon(Icons.layers_outlined, null),
    ),
    (
      (n) => n.contains('solid') || n.contains('cleancode'),
      const TechIcon(Icons.verified_outlined, null),
    ),
    (
      (n) => n.contains('review') || n.contains('pullrequest'),
      const TechIcon(Icons.rate_review_outlined, null),
    ),
    (
      (n) => n.contains('debug'),
      const TechIcon(Icons.bug_report_outlined, null),
    ),
    (
      (n) => n.startsWith('ai') || n.contains('aiassisted'),
      const TechIcon(Icons.auto_awesome_outlined, null),
    ),
    (
      (n) => n.contains('typescriptjavascript'),
      const TechIcon(TechLogos.typescript, TechColors.typescript),
    ),
  ];

  static const fallback = TechIcon(Icons.code_rounded, null);

  static TechIcon of(String name) {
    final n = _norm(name);
    for (final (test, icon) in _rules) {
      if (test(n)) return icon;
    }
    return fallback;
  }

  /// Color to draw with on [surface]: the brand color, nudged towards
  /// [text] until it is clearly visible (black logos on dark, yellow on
  /// white...). Generic icons use [primary].
  Color colorOn(Color surface, Color text, Color primary) {
    final c = brand;
    if (c == null) return primary;
    for (var t = 0.0; t <= 1.0; t += 0.1) {
      final mixed = Color.lerp(c, text, t)!;
      if (contrast(mixed, surface) >= 3.5) return mixed;
    }
    return text;
  }

  /// WCAG contrast ratio between two colors.
  static double contrast(Color a, Color b) {
    final la = a.computeLuminance(), lb = b.computeLuminance();
    final hi = la > lb ? la : lb, lo = la > lb ? lb : la;
    return (hi + 0.05) / (lo + 0.05);
  }
}

/// Small logo for a tech name, colored for the current theme.
class TechLogo extends StatelessWidget {
  const TechLogo(this.name, {super.key, this.size = 18, this.surface});

  final String name;
  final double size;

  /// Background the logo sits on (defaults to the card surface).
  final Color? surface;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final t = TechIcon.of(name);
    return Icon(
      t.icon,
      size: size,
      color: t.colorOn(surface ?? p.surface, p.textPrimary, p.primary),
      semanticLabel: null,
    );
  }
}

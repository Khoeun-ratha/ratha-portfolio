import 'package:flutter/material.dart';
import 'package:simple_icons/simple_icons.dart';

import '../theme/theme.dart';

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
      const TechIcon(SimpleIcons.flutter, SimpleIconColors.flutter),
    ),
    (
      (n) => n == 'dart' || n.startsWith('dart'),
      const TechIcon(SimpleIcons.dart, SimpleIconColors.dart),
    ),
    (
      (n) => n.contains('typescript'),
      const TechIcon(SimpleIcons.typescript, SimpleIconColors.typescript),
    ),
    (
      (n) => n.contains('node'),
      const TechIcon(SimpleIcons.nodedotjs, SimpleIconColors.nodedotjs),
    ),
    (
      (n) => n.contains('javascript'),
      const TechIcon(SimpleIcons.javascript, SimpleIconColors.javascript),
    ),
    (
      (n) => n.contains('jquery'),
      const TechIcon(SimpleIcons.jquery, SimpleIconColors.jquery),
    ),
    ((n) => n == 'php', const TechIcon(SimpleIcons.php, SimpleIconColors.php)),
    (
      (n) => n == 'java',
      const TechIcon(SimpleIcons.openjdk, SimpleIconColors.openjdk),
    ),
    (
      (n) => n.contains('python'),
      const TechIcon(SimpleIcons.python, SimpleIconColors.python),
    ),
    (
      (n) => n.contains('tailwind'),
      const TechIcon(SimpleIcons.tailwindcss, SimpleIconColors.tailwindcss),
    ),
    (
      (n) => n.contains('html'),
      const TechIcon(SimpleIcons.html5, SimpleIconColors.html5),
    ),
    ((n) => n == 'css', const TechIcon(SimpleIcons.css, SimpleIconColors.css)),
    (
      (n) => n.contains('angular'),
      const TechIcon(SimpleIcons.angular, SimpleIconColors.angular),
    ),
    (
      (n) => n == 'pinia',
      const TechIcon(SimpleIcons.pinia, SimpleIconColors.pinia),
    ),
    (
      (n) => n.contains('vue'),
      const TechIcon(SimpleIcons.vuedotjs, SimpleIconColors.vuedotjs),
    ),
    (
      (n) => n.contains('laravel'),
      const TechIcon(SimpleIcons.laravel, SimpleIconColors.laravel),
    ),
    (
      (n) => n.contains('fastapi'),
      const TechIcon(SimpleIcons.fastapi, SimpleIconColors.fastapi),
    ),
    (
      (n) => n.contains('bootstrap'),
      const TechIcon(SimpleIcons.bootstrap, SimpleIconColors.bootstrap),
    ),
    (
      (n) => n.contains('mysql'),
      const TechIcon(SimpleIcons.mysql, SimpleIconColors.mysql),
    ),
    (
      (n) =>
          n.contains('firebase') ||
          n.contains('firestore') ||
          n.contains('cloudfunctions'),
      const TechIcon(SimpleIcons.firebase, SimpleIconColors.firebase),
    ),
    (
      (n) => n.contains('googleplay'),
      const TechIcon(SimpleIcons.googleplay, SimpleIconColors.googleplay),
    ),
    (
      (n) => n.contains('googlemaps'),
      const TechIcon(SimpleIcons.googlemaps, SimpleIconColors.googlemaps),
    ),
    (
      (n) => n == 'vite',
      const TechIcon(SimpleIcons.vite, SimpleIconColors.vite),
    ),
    (
      (n) => n.contains('docker'),
      const TechIcon(SimpleIcons.docker, SimpleIconColors.docker),
    ),
    (
      (n) => n.contains('github'),
      const TechIcon(SimpleIcons.github, SimpleIconColors.github),
    ),
    ((n) => n == 'git', const TechIcon(SimpleIcons.git, SimpleIconColors.git)),
    (
      (n) => n.contains('getx'),
      const TechIcon(SimpleIcons.getx, SimpleIconColors.getx),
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
      const TechIcon(SimpleIcons.typescript, SimpleIconColors.typescript),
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
      if (_contrast(mixed, surface) >= 3.5) return mixed;
    }
    return text;
  }

  static double _contrast(Color a, Color b) {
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

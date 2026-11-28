import 'package:flutter/material.dart';

import 'pages/style_preview_page.dart';
import 'theme/theme.dart';

class PortfolioApp extends StatelessWidget {
  const PortfolioApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeController,
      builder: (_, mode, _) => MaterialApp(
        title: 'Portfolio',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        themeMode: mode,
        themeAnimationDuration: AppMotion.themeSwitch,
        themeAnimationCurve: AppMotion.hoverCurve,
        // Smaller headings on phones.
        builder: (context, child) {
          if (!context.isMobile) return child!;
          final theme = Theme.of(context);
          return Theme(
            data: theme.copyWith(
              textTheme: AppTypography.mobile(theme.textTheme),
            ),
            child: child!,
          );
        },
        // TODO(step 6): replace with HomePage.
        home: const StylePreviewPage(),
      ),
    );
  }
}

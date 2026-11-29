import 'package:flutter/material.dart';

import 'pages/home_page.dart';
import 'services/portfolio_repository.dart';
import 'theme/theme.dart';

class PortfolioApp extends StatelessWidget {
  const PortfolioApp({super.key, required this.repository});

  final PortfolioRepository repository;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeController,
      builder: (_, mode, _) => MaterialApp(
        title: 'Khoeun Ratha | Software Developer',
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
        home: HomePage(repository: repository),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio/theme/theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('palette animates fully from light to dark', () {
    final end = AppPalette.light.lerp(AppPalette.dark, 1);
    expect(end.background, AppPalette.dark.background);
    expect(end.primary, AppPalette.dark.primary);
    expect(
      AppPalette.light.lerp(AppPalette.dark, 0).primary,
      AppPalette.light.primary,
    );
  });

  test('theme controller toggles and remembers the choice', () async {
    SharedPreferences.setMockInitialValues({});
    final c = ThemeController();
    await c.load();
    expect(c.value, ThemeMode.system);

    await c.toggle(Brightness.light);
    expect(c.value, ThemeMode.dark);

    final reloaded = ThemeController();
    await reloaded.load();
    expect(reloaded.value, ThemeMode.dark);

    await reloaded.toggle(Brightness.dark);
    expect(reloaded.value, ThemeMode.light);
  });

  test('bad saved value falls back to system', () async {
    SharedPreferences.setMockInitialValues({'theme_mode': 99});
    final c = ThemeController();
    await c.load();
    expect(c.value, ThemeMode.system);
  });
}

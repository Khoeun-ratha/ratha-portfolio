import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Light / dark / system mode, saved between visits (STEP 5B-D).
class ThemeController extends ValueNotifier<ThemeMode> {
  ThemeController() : super(ThemeMode.system);

  static const _key = 'theme_mode';

  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final i = prefs.getInt(_key);
      if (i != null && i >= 0 && i < ThemeMode.values.length) {
        value = ThemeMode.values[i];
      }
    } catch (_) {
      // Storage blocked (e.g. private browsing): keep following the system.
    }
  }

  /// Switch to the opposite of what is on screen now, and remember it.
  Future<void> toggle(Brightness current) async {
    value = current == Brightness.dark ? ThemeMode.light : ThemeMode.dark;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_key, value.index);
    } catch (_) {
      // Not saved; the toggle still works for this visit.
    }
  }
}

/// One controller for the whole app.
final themeController = ThemeController();

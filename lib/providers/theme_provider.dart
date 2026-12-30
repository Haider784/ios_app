import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/constants/app_colors.dart';

/// Central place for the user's manual appearance settings: light/dark
/// mode, accent color scheme, and font size. All three are persisted on
/// device via SharedPreferences so they survive app restarts, and are
/// exposed as [ValueNotifier]s so any screen can listen and rebuild.
class ThemeProvider {
  static final ValueNotifier<ThemeMode> themeMode =
      ValueNotifier(ThemeMode.light);

  static final ValueNotifier<Color> accentColor = ValueNotifier(AppColors.gold);

  /// 0.9 = Small, 1.0 = Medium (default), 1.15 = Large.
  static final ValueNotifier<double> fontScale = ValueNotifier(1.0);

  static const _kThemeModeKey = 'settings_theme_mode';
  static const _kAccentColorKey = 'settings_accent_color';
  static const _kFontScaleKey = 'settings_font_scale';

  /// Named accent color presets shown on the Settings screen. "Gold" is
  /// the app's original default color.
  static const Map<String, Color> accentPresets = {
    'Gold': AppColors.gold,
    'Royal Blue': Color(0xFF3B5BDB),
    'Emerald': Color(0xFF12B76A),
    'Purple': Color(0xFF7C3AED),
    'Crimson': Color(0xFFE11D48),
    'Teal': Color(0xFF0D9488),
  };

  static const Map<String, double> fontScalePresets = {
    'Small': 0.9,
    'Medium': 1.0,
    'Large': 1.15,
  };

  /// Loads previously-saved settings, if any. Call once before runApp().
  static Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();

    final savedMode = prefs.getString(_kThemeModeKey);
    if (savedMode == 'dark') themeMode.value = ThemeMode.dark;
    if (savedMode == 'light') themeMode.value = ThemeMode.light;

    final savedAccent = prefs.getInt(_kAccentColorKey);
    if (savedAccent != null) accentColor.value = Color(savedAccent);

    final savedScale = prefs.getDouble(_kFontScaleKey);
    if (savedScale != null) fontScale.value = savedScale;
  }

  static Future<void> toggleTheme() async {
    themeMode.value =
        themeMode.value == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    await _persistThemeMode();
  }

  static Future<void> setDarkMode(bool isDark) async {
    themeMode.value = isDark ? ThemeMode.dark : ThemeMode.light;
    await _persistThemeMode();
  }

  static Future<void> setAccentColor(Color color) async {
    accentColor.value = color;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_kAccentColorKey, color.value);
  }

  static Future<void> setFontScale(double scale) async {
    fontScale.value = scale;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_kFontScaleKey, scale);
  }

  static Future<void> _persistThemeMode() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _kThemeModeKey,
      themeMode.value == ThemeMode.dark ? 'dark' : 'light',
    );
  }

  static bool get isDark => themeMode.value == ThemeMode.dark;
}
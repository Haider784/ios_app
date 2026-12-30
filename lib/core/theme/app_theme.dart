import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

class AppTheme {
  /// [accent] comes from the user's Settings screen (default is
  /// [AppColors.gold]) and drives the app's primary/highlight color.
  static ThemeData lightTheme(Color accent) => ThemeData(
    brightness: Brightness.light,
    scaffoldBackgroundColor: AppColors.background,
    fontFamily: 'Inter',
    colorScheme: ColorScheme.light(
      primary: accent,
      surface: Colors.white,
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.all(accent),
      trackColor: WidgetStateProperty.all(accent.withOpacity(0.4)),
    ),
    cardColor: Colors.white,
    extensions: [AppThemeExtension.light],
  );

  static ThemeData darkTheme(Color accent) => ThemeData(
    brightness: Brightness.dark,
    scaffoldBackgroundColor: const Color(0xFF0B0F1A),
    fontFamily: 'Inter',
    colorScheme: ColorScheme.dark(
      primary: accent,
      surface: const Color(0xFF161B2C),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.all(accent),
      trackColor: WidgetStateProperty.all(accent.withOpacity(0.4)),
    ),
    cardColor: const Color(0xFF161B2C),
    extensions: [AppThemeExtension.dark],
  );
}

/// Custom theme extension for colors that ThemeData doesn't cover directly
class AppThemeExtension extends ThemeExtension<AppThemeExtension> {
  final Color cardBg;
  final Color heroCardBg;
  final Color textPrimary;
  final Color textSecondary;
  final Color bottomNavBg;
  final double iconTileOpacity;

  const AppThemeExtension({
    required this.cardBg,
    required this.heroCardBg,
    required this.textPrimary,
    required this.textSecondary,
    required this.bottomNavBg,
    required this.iconTileOpacity,
  });

  static const light = AppThemeExtension(
    cardBg: Colors.white,
    heroCardBg: AppColors.navyDark,
    textPrimary: Color(0xFF1A1A2E),
    textSecondary: AppColors.textGrey,
    bottomNavBg: Colors.white,
    iconTileOpacity: 1.0,
  );

  static const dark = AppThemeExtension(
    cardBg: Color(0xFF161B2C),
    heroCardBg: Color(0xFF1C2540), // slightly lighter navy for hero card contrast
    textPrimary: Colors.white,
    textSecondary: Color(0xFF9AA0B4),
    bottomNavBg: Color(0xFF0B0F1A),
    iconTileOpacity: 0.15,
  );

  @override
  AppThemeExtension copyWith({
    Color? cardBg,
    Color? heroCardBg,
    Color? textPrimary,
    Color? textSecondary,
    Color? bottomNavBg,
    double? iconTileOpacity,
  }) {
    return AppThemeExtension(
      cardBg: cardBg ?? this.cardBg,
      heroCardBg: heroCardBg ?? this.heroCardBg,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      bottomNavBg: bottomNavBg ?? this.bottomNavBg,
      iconTileOpacity: iconTileOpacity ?? this.iconTileOpacity,
    );
  }

  @override
  ThemeExtension<AppThemeExtension> lerp(
      ThemeExtension<AppThemeExtension>? other, double t) {
    if (other is! AppThemeExtension) return this;
    return AppThemeExtension(
      cardBg: Color.lerp(cardBg, other.cardBg, t)!,
      heroCardBg: Color.lerp(heroCardBg, other.heroCardBg, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      bottomNavBg: Color.lerp(bottomNavBg, other.bottomNavBg, t)!,
      iconTileOpacity: t < 0.5 ? iconTileOpacity : other.iconTileOpacity,
    );
  }
}
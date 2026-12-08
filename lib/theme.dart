import 'package:flutter/material.dart';

/// Mode clair / sombre, modifiable depuis l'écran Profil.
final ValueNotifier<ThemeMode> themeMode = ValueNotifier(ThemeMode.system);

class AppColors {
  AppColors._();

  static const primary = Color(0xFF5B5BD6);
  static const violet = Color(0xFF9B6BF2);
  static const success = Color(0xFF22A06B);
  static const warning = Color(0xFFF5A524);
  static const danger = Color(0xFFE5484D);

  static const gradient = LinearGradient(
    colors: [primary, violet],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  /// Couleurs attribuées aux cours.
  static const course = <Color>[
    Color(0xFF5B5BD6),
    Color(0xFF0E9F9A),
    Color(0xFFF2711C),
    Color(0xFFE03E8C),
    Color(0xFF2F80ED),
    Color(0xFF3BA55C),
  ];
}

/// Couleur stable associée à un cours.
Color courseColor(String courseId) {
  final sum = courseId.codeUnits.fold<int>(0, (a, b) => a + b);
  return AppColors.course[sum % AppColors.course.length];
}

ThemeData _build(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final scheme = ColorScheme.fromSeed(
    seedColor: AppColors.primary,
    brightness: brightness,
  );
  final cardColor = dark ? const Color(0xFF1B1C2B) : Colors.white;
  final border = dark ? const Color(0xFF2A2B3D) : const Color(0xFFE7E8F0);

  OutlineInputBorder inputBorder(Color color, [double width = 1]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: color, width: width),
      );

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: dark
        ? const Color(0xFF11121C)
        : const Color(0xFFF5F6FB),
    textTheme: const TextTheme(
      headlineLarge: TextStyle(
        fontSize: 30,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.5,
      ),
      headlineSmall: TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
      titleLarge: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
      titleMedium: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      bodyLarge: TextStyle(fontSize: 16),
    ),
    appBarTheme: const AppBarTheme(
      centerTitle: false,
      scrolledUnderElevation: 0,
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: cardColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: border),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: cardColor,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: inputBorder(border),
      enabledBorder: inputBorder(border),
      focusedBorder: inputBorder(AppColors.primary, 1.6),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: cardColor,
      elevation: 0,
      height: 68,
      indicatorColor: AppColors.primary.withValues(alpha: 0.15),
      labelTextStyle: const WidgetStatePropertyAll(
        TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
  );
}

final ThemeData appTheme = _build(Brightness.light);
final ThemeData appDarkTheme = _build(Brightness.dark);

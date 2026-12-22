import 'package:material_ui/material_ui.dart';

abstract final class PixelDayColors {
  static const Color background = Color(0xFFFAF9FD);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color textPrimary = Color(0xFF27243B);
  static const Color primary = Color(0xFF57409A);
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color emptyCell = Color(0xFFECEBF2);
  static const Color error = Color(0xFFA52B37);
}

abstract final class PixelDaySpacing {
  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 12.0;
  static const double lg = 16.0;
  static const double xl = 24.0;
}

abstract final class PixelDayRadius {
  static const double card = 18.0;
  static const double pixel = 5.0;
}

abstract final class PixelDayBreakpoints {
  static const double tablet = 600.0;
  static const double maxFormWidth = 560.0;
}

abstract final class PixelDayTheme {
  static ThemeData light() {
    final baseScheme = ColorScheme.fromSeed(
      seedColor: PixelDayColors.primary,
      surface: PixelDayColors.surface,
      error: PixelDayColors.error,
    );

    final colorScheme = baseScheme.copyWith(
      primary: PixelDayColors.primary,
      onPrimary: PixelDayColors.onPrimary,
      surface: PixelDayColors.surface,
      onSurface: PixelDayColors.textPrimary,
      error: PixelDayColors.error,
      onError: Colors.white,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: PixelDayColors.background,
      cardTheme: CardThemeData(
        color: PixelDayColors.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(PixelDayRadius.card),
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: PixelDayColors.background,
        foregroundColor: PixelDayColors.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      navigationBarTheme: const NavigationBarThemeData(
        backgroundColor: PixelDayColors.surface,
        indicatorColor: PixelDayColors.emptyCell,
      ),
      navigationRailTheme: const NavigationRailThemeData(
        backgroundColor: PixelDayColors.surface,
        indicatorColor: PixelDayColors.emptyCell,
      ),
      textTheme: const TextTheme(
        headlineMedium: TextStyle(
          fontSize: 26,
          fontWeight: FontWeight.w700,
          color: PixelDayColors.textPrimary,
        ),
        titleLarge: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: PixelDayColors.textPrimary,
        ),
        bodyLarge: TextStyle(
          fontSize: 16,
          color: PixelDayColors.textPrimary,
        ),
        labelLarge: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: PixelDayColors.textPrimary,
        ),
      ),
    );
  }
}

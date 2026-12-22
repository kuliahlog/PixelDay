import 'package:material_ui/material_ui.dart';

abstract final class PixelDayColors {
  static const Color background = Color(0xFFFAF9FD);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color textPrimary = Color(0xFF27243B);
  static const Color textSecondary = Color(0xFF5D5876);
  static const Color border = Color(0xFFE6E2F0);
  static const Color primary = Color(0xFF57409A);
  static const Color primarySoft = Color(0xFFF1EEFA);
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color emptyCell = Color(0xFFECEBF2);
  static const Color error = Color(0xFFA52B37);
  static const Color errorSoft = Color(0xFFFDF2F3);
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
  static const double control = 12.0;
  static const double input = 14.0;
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
      onSurfaceVariant: PixelDayColors.textSecondary,
      outline: PixelDayColors.border,
      outlineVariant: PixelDayColors.border,
      error: PixelDayColors.error,
      onError: Colors.white,
    );

    final controlShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(PixelDayRadius.control),
    );
    final inputBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(PixelDayRadius.input),
      borderSide: const BorderSide(color: PixelDayColors.border),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: PixelDayColors.background,
      dividerTheme: const DividerThemeData(
        color: PixelDayColors.border,
        thickness: 1,
        space: 1,
      ),
      cardTheme: CardThemeData(
        color: PixelDayColors.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(PixelDayRadius.card),
          side: const BorderSide(color: PixelDayColors.border),
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: PixelDayColors.background,
        foregroundColor: PixelDayColors.textPrimary,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.2,
          color: PixelDayColors.textPrimary,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: PixelDayColors.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: PixelDaySpacing.lg,
          vertical: 14,
        ),
        border: inputBorder,
        enabledBorder: inputBorder,
        disabledBorder: inputBorder.copyWith(
          borderSide: BorderSide(
            color: PixelDayColors.border.withValues(alpha: 0.7),
          ),
        ),
        focusedBorder: inputBorder.copyWith(
          borderSide: const BorderSide(
            color: PixelDayColors.primary,
            width: 1.5,
          ),
        ),
        errorBorder: inputBorder.copyWith(
          borderSide: const BorderSide(color: PixelDayColors.error),
        ),
        focusedErrorBorder: inputBorder.copyWith(
          borderSide: const BorderSide(
            color: PixelDayColors.error,
            width: 1.5,
          ),
        ),
        labelStyle: const TextStyle(
          color: PixelDayColors.textSecondary,
          fontWeight: FontWeight.w500,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          elevation: 0,
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: PixelDaySpacing.md,
          ),
          shape: controlShape,
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.1,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.symmetric(
            horizontal: 18,
            vertical: PixelDaySpacing.md,
          ),
          backgroundColor: PixelDayColors.surface,
          foregroundColor: PixelDayColors.textPrimary,
          side: const BorderSide(color: PixelDayColors.border),
          shape: controlShape,
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.1,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(44, 44),
          padding: const EdgeInsets.symmetric(
            horizontal: PixelDaySpacing.md,
            vertical: PixelDaySpacing.sm,
          ),
          foregroundColor: PixelDayColors.primary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          textStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          visualDensity: VisualDensity.standard,
          minimumSize: const WidgetStatePropertyAll(Size(48, 44)),
          padding: const WidgetStatePropertyAll(
            EdgeInsets.symmetric(horizontal: PixelDaySpacing.lg),
          ),
          side: const WidgetStatePropertyAll(
            BorderSide(color: PixelDayColors.border),
          ),
          shape: WidgetStatePropertyAll(controlShape),
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return PixelDayColors.primarySoft;
            }
            return PixelDayColors.surface;
          }),
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return PixelDayColors.primary;
            }
            return PixelDayColors.textSecondary;
          }),
          textStyle: const WidgetStatePropertyAll(
            TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
          ),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 70,
        elevation: 0,
        backgroundColor: PixelDayColors.surface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: PixelDayColors.primarySoft,
        indicatorShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(PixelDayRadius.control),
        ),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          return IconThemeData(
            color: states.contains(WidgetState.selected)
                ? PixelDayColors.primary
                : PixelDayColors.textSecondary,
          );
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          return TextStyle(
            fontSize: 12,
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w700
                : FontWeight.w500,
            color: states.contains(WidgetState.selected)
                ? PixelDayColors.primary
                : PixelDayColors.textSecondary,
          );
        }),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: PixelDayColors.surface,
        indicatorColor: PixelDayColors.primarySoft,
        indicatorShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(PixelDayRadius.control),
        ),
        selectedIconTheme: const IconThemeData(color: PixelDayColors.primary),
        unselectedIconTheme: const IconThemeData(
          color: PixelDayColors.textSecondary,
        ),
        selectedLabelTextStyle: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: PixelDayColors.primary,
        ),
        unselectedLabelTextStyle: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: PixelDayColors.textSecondary,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        elevation: 0,
        backgroundColor: PixelDayColors.textPrimary,
        contentTextStyle: const TextStyle(
          color: PixelDayColors.onPrimary,
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(PixelDayRadius.control),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: PixelDayColors.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(PixelDayRadius.card),
          side: const BorderSide(color: PixelDayColors.border),
        ),
      ),
      textTheme: const TextTheme(
        headlineMedium: TextStyle(
          fontSize: 26,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.4,
          height: 1.2,
          color: PixelDayColors.textPrimary,
        ),
        titleLarge: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.2,
          height: 1.25,
          color: PixelDayColors.textPrimary,
        ),
        titleMedium: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          height: 1.35,
          color: PixelDayColors.textPrimary,
        ),
        bodyLarge: TextStyle(
          fontSize: 16,
          height: 1.5,
          color: PixelDayColors.textPrimary,
        ),
        bodyMedium: TextStyle(
          fontSize: 14,
          height: 1.45,
          color: PixelDayColors.textSecondary,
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

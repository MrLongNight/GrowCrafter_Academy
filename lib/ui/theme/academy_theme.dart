import 'package:material_ui/material_ui.dart';

/// Central color, component and spacing system for the Academy interface.
abstract final class AcademyTheme {
  static const outline = Color(0xFF3B2A20);
  static const plantGreen = Color(0xFF5FAE4B);
  static const darkGreen = Color(0xFF3E7F3A);
  static const wallBeige = Color(0xFFF2D9B3);
  static const wood = Color(0xFFB67B4B);
  static const tent = Color(0xFF2B2B33);
  static const silver = Color(0xFFC9D1D6);
  static const accentOrange = Color(0xFFF28C28);
  static const accentBlue = Color(0xFF4C9BE8);

  static ThemeData light() {
    final scheme =
        ColorScheme.fromSeed(
          seedColor: darkGreen,
          brightness: Brightness.light,
        ).copyWith(
          primary: const Color(0xFF336B30),
          onPrimary: Colors.white,
          secondary: const Color(0xFF8A4B08),
          onSecondary: Colors.white,
          tertiary: const Color(0xFF1F65AD),
          onTertiary: Colors.white,
          surface: const Color(0xFFFFFCF7),
        );
    return ThemeData(
      colorScheme: scheme,
      scaffoldBackgroundColor: const Color(0xFFF7F3EB),
      focusColor: accentBlue.withValues(alpha: 0.18),
      hoverColor: darkGreen.withValues(alpha: 0.08),
      splashColor: accentOrange.withValues(alpha: 0.18),
      highlightColor: darkGreen.withValues(alpha: 0.05),
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        centerTitle: false,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(48, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(48, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          minimumSize: const Size(48, 48),
          tapTargetSize: MaterialTapTargetSize.padded,
        ),
      ),
    );
  }
}

/// Shared spacing scale; values are logical pixels.
abstract final class AcademySpacing {
  static const double xSmall = 4;
  static const double small = 8;
  static const double medium = 12;
  static const double large = 16;
  static const double xLarge = 24;
  static const double xxLarge = 32;
}

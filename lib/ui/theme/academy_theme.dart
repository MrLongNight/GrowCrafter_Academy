import 'package:growcrafter_academy/ui/comic/comic_palette.dart';
import 'package:material_ui/material_ui.dart';

/// Central warm botanical theme system for GrowCrafter Academy.
abstract final class AcademyTheme {
  static const outline = Color(0xFF2C221E);
  static const plantGreen = Color(0xFF4F9D69);
  static const darkGreen = Color(0xFF356D49);
  static const wallBeige = Color(0xFFF5E2C8);
  static const panelCream = Color(0xFFFAF0E4);
  static const darkBackground = Color(0xFF1A1D1A);
  static const darkSurface = Color(0xFF242924);
  static const darkText = Color(0xFFEFE6D8);
  static const darkAccent = Color(0xFF5FB878);
  static const accentOrange = ComicPalette.orange;
  static const accentBlue = ComicPalette.blueLight;

  /// Builds the warm cream-and-espresso light theme.
  static ThemeData light() {
    final scheme =
        ColorScheme.fromSeed(
          seedColor: plantGreen,
          brightness: Brightness.light,
        ).copyWith(
          primary: plantGreen,
          onPrimary: Colors.white,
          secondary: const Color(0xFF8A4B08),
          onSecondary: Colors.white,
          tertiary: const Color(0xFF4C8060),
          onTertiary: Colors.white,
          surface: panelCream,
          onSurface: outline,
          outline: outline,
          error: const Color(0xFF9B1C1C),
          onError: Colors.white,
        );
    final text = _brandText(
      ThemeData.light().textTheme.apply(
        bodyColor: outline,
        displayColor: outline,
      ),
    );
    return ThemeData(
      colorScheme: scheme,
      textTheme: text,
      scaffoldBackgroundColor: wallBeige,
      cardColor: panelCream,
      appBarTheme: AppBarTheme(
        backgroundColor: wallBeige,
        foregroundColor: outline,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: text.titleLarge,
        shape: const Border(bottom: BorderSide(color: outline, width: 2)),
      ),
      focusColor: accentBlue.withValues(alpha: 0.18),
      hoverColor: plantGreen.withValues(alpha: 0.08),
      splashColor: accentOrange.withValues(alpha: 0.18),
      highlightColor: plantGreen.withValues(alpha: 0.05),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: plantGreen,
          foregroundColor: Colors.white,
          minimumSize: const Size(48, 48),
          elevation: 0,
          shadowColor: Colors.transparent,
          side: const BorderSide(color: outline, width: 2),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: text.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: outline,
          minimumSize: const Size(48, 48),
          side: const BorderSide(color: outline, width: 2),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: text.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: darkGreen,
          minimumSize: const Size(48, 48),
          textStyle: text.labelLarge,
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          minimumSize: const Size(44, 44),
          tapTargetSize: MaterialTapTargetSize.padded,
          foregroundColor: outline,
        ),
      ),
    );
  }

  /// Builds the warm-slate and botanical-accent dark theme.
  static ThemeData dark() {
    final scheme =
        ColorScheme.fromSeed(
          seedColor: darkAccent,
          brightness: Brightness.dark,
        ).copyWith(
          primary: darkAccent,
          onPrimary: const Color(0xFF102016),
          secondary: const Color(0xFFB88A5B),
          onSecondary: const Color(0xFF1A1D1A),
          tertiary: const Color(0xFF93B88C),
          onTertiary: const Color(0xFF1A1D1A),
          surface: darkSurface,
          onSurface: darkText,
          outline: const Color(0xFF778575),
          error: const Color(0xFFE28B83),
          onError: const Color(0xFF2B1513),
        );
    final text = _brandText(
      ThemeData.dark().textTheme.apply(
        bodyColor: darkText,
        displayColor: darkText,
      ),
    );
    return ThemeData(
      colorScheme: scheme,
      textTheme: text,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: darkBackground,
      cardColor: darkSurface,
      appBarTheme: AppBarTheme(
        backgroundColor: darkBackground,
        foregroundColor: darkText,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: text.titleLarge,
        shape: const Border(
          bottom: BorderSide(color: Color(0xFF647460), width: 2),
        ),
      ),
      focusColor: darkAccent.withValues(alpha: 0.22),
      hoverColor: darkAccent.withValues(alpha: 0.12),
      splashColor: darkAccent.withValues(alpha: 0.18),
      highlightColor: darkAccent.withValues(alpha: 0.08),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: darkAccent,
          foregroundColor: const Color(0xFF102016),
          minimumSize: const Size(48, 48),
          elevation: 0,
          side: const BorderSide(color: Color(0xFF607B62), width: 2),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: text.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: darkText,
          minimumSize: const Size(48, 48),
          side: const BorderSide(color: Color(0xFF778575), width: 2),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: text.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: darkAccent,
          minimumSize: const Size(48, 48),
          textStyle: text.labelLarge,
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          minimumSize: const Size(44, 44),
          tapTargetSize: MaterialTapTargetSize.padded,
          foregroundColor: darkText,
        ),
      ),
    );
  }

  static TextTheme _brandText(TextTheme source) => source.copyWith(
    displayLarge: source.displayLarge?.copyWith(
      fontWeight: FontWeight.w900,
      letterSpacing: -1.2,
    ),
    displayMedium: source.displayMedium?.copyWith(
      fontWeight: FontWeight.w900,
      letterSpacing: -0.8,
    ),
    headlineLarge: source.headlineLarge?.copyWith(fontWeight: FontWeight.w900),
    headlineMedium: source.headlineMedium?.copyWith(
      fontWeight: FontWeight.w800,
    ),
    titleLarge: source.titleLarge?.copyWith(fontWeight: FontWeight.w800),
    labelLarge: source.labelLarge?.copyWith(fontWeight: FontWeight.w800),
  );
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

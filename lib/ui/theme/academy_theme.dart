import 'package:growcrafter_academy/ui/comic/comic_palette.dart';
import 'package:material_ui/material_ui.dart';

/// Central color, component and typography system for the comic interface.
abstract final class AcademyTheme {
  static const outline = ComicPalette.ink;
  static const plantGreen = ComicPalette.green;
  static const darkGreen = ComicPalette.greenDark;
  static const wallBeige = ComicPalette.paper;
  static const wood = ComicPalette.wood;
  static const tent = Color(0xFF2B2B33);
  static const silver = Color(0xFFC9D1D6);
  static const accentOrange = ComicPalette.orange;
  static const accentBlue = ComicPalette.blueLight;

  /// Builds the warm-paper theme with strong outlines and readable contrast.
  static ThemeData light() {
    final scheme =
        ColorScheme.fromSeed(
          seedColor: darkGreen,
          brightness: Brightness.light,
        ).copyWith(
          primary: darkGreen,
          onPrimary: Colors.white,
          secondary: const Color(0xFF8A4B08),
          onSecondary: Colors.white,
          tertiary: ComicPalette.blue,
          onTertiary: Colors.white,
          surface: ComicPalette.paperLight,
          onSurface: outline,
          error: const Color(0xFF9B1C1C),
          onError: Colors.white,
        );
    final baseText = ThemeData.light().textTheme.apply(
      bodyColor: outline,
      displayColor: outline,
    );
    final comicText = baseText.copyWith(
      displayLarge: baseText.displayLarge?.copyWith(
        fontWeight: FontWeight.w900,
        letterSpacing: -1.2,
      ),
      displayMedium: baseText.displayMedium?.copyWith(
        fontWeight: FontWeight.w900,
        letterSpacing: -0.8,
      ),
      headlineLarge: baseText.headlineLarge?.copyWith(
        fontWeight: FontWeight.w900,
      ),
      headlineMedium: baseText.headlineMedium?.copyWith(
        fontWeight: FontWeight.w800,
      ),
      titleLarge: baseText.titleLarge?.copyWith(fontWeight: FontWeight.w800),
      labelLarge: baseText.labelLarge?.copyWith(fontWeight: FontWeight.w800),
    );

    return ThemeData(
      colorScheme: scheme,
      textTheme: comicText,
      scaffoldBackgroundColor: wallBeige,
      appBarTheme: AppBarTheme(
        backgroundColor: wallBeige,
        foregroundColor: outline,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: comicText.titleLarge,
        shape: const Border(bottom: BorderSide(color: outline, width: 2.5)),
      ),
      focusColor: accentBlue.withValues(alpha: 0.18),
      hoverColor: darkGreen.withValues(alpha: 0.08),
      splashColor: accentOrange.withValues(alpha: 0.18),
      highlightColor: darkGreen.withValues(alpha: 0.05),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: plantGreen,
          foregroundColor: outline,
          minimumSize: const Size(48, 48),
          elevation: 0,
          shadowColor: Colors.transparent,
          side: const BorderSide(color: outline, width: 2.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: comicText.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: outline,
          minimumSize: const Size(48, 48),
          side: const BorderSide(color: outline, width: 2.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: comicText.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: darkGreen,
          minimumSize: const Size(48, 48),
          textStyle: comicText.labelLarge,
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          minimumSize: const Size(48, 48),
          tapTargetSize: MaterialTapTargetSize.padded,
          foregroundColor: outline,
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

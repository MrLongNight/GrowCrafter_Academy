import 'package:material_ui/material_ui.dart';

/// Color and shape constants for the 2D comic interface.
abstract final class ComicPalette {
  /// Dark ink used for outlines and readable text.
  static const Color ink = Color(0xFF3B2A20);

  /// Warm mid-tone paper.
  static const Color paper = Color(0xFFF2D9B3);

  /// Light paper used for panels and device interiors.
  static const Color paperLight = Color(0xFFFFF5E1);

  /// Wood and counter surfaces.
  static const Color wood = Color(0xFFB67B4B);

  /// Plant and positive-action green.
  static const Color green = Color(0xFF5FAE4B);

  /// Dark green used for strong foreground contrast.
  static const Color greenDark = Color(0xFF336B30);

  /// Orange accent.
  static const Color orange = Color(0xFFF28C28);

  /// Deep blue accent.
  static const Color blue = Color(0xFF1F65AD);

  /// Light blue accent.
  static const Color blueLight = Color(0xFF4C9BE8);

  /// Outline thickness used by standard panels.
  static const double outlineWidth = 2.75;

  /// Zero-blur, offset shadow characteristic of cel-shaded artwork.
  static const Offset shadowOffset = Offset(4, 4);

  /// Standard comic panel corner radius.
  static const double panelRadius = 18;

  /// Minimum interactive target in logical pixels.
  static const double minimumTouchSize = 48;
}

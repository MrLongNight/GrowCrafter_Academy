import 'package:growcrafter_academy/ui/comic/comic_palette.dart';
import 'package:material_ui/material_ui.dart';

/// Paper-like panel with ink outline and a hard cel-shaded shadow.
class ComicPanel extends StatelessWidget {
  /// Creates a comic panel around [child].
  const ComicPanel({
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.backgroundColor = ComicPalette.paperLight,
    this.margin = EdgeInsets.zero,
    this.radius = ComicPalette.panelRadius,
    this.showShadow = true,
    super.key,
  });

  /// Content placed inside the outlined panel.
  final Widget child;

  /// Inner panel padding.
  final EdgeInsetsGeometry padding;

  /// Panel fill.
  final Color backgroundColor;

  /// Outer spacing.
  final EdgeInsetsGeometry margin;

  /// Corner radius in logical pixels.
  final double radius;

  /// Whether to render the hard-offset outline shadow.
  final bool showShadow;

  @override
  Widget build(BuildContext context) => Container(
    margin: margin,
    padding: padding,
    decoration: BoxDecoration(
      color: backgroundColor,
      border: Border.all(
        color: ComicPalette.ink,
        width: ComicPalette.outlineWidth,
      ),
      borderRadius: BorderRadius.circular(radius),
      boxShadow: showShadow
          ? const [
              BoxShadow(
                color: ComicPalette.ink,
                offset: ComicPalette.shadowOffset,
                blurRadius: 0,
              ),
            ]
          : null,
    ),
    child: Material(type: MaterialType.transparency, child: child),
  );
}

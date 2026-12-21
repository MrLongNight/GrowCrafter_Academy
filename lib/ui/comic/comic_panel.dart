import 'package:growcrafter_academy/ui/comic/comic_palette.dart';
import 'package:material_ui/material_ui.dart';

/// Paper-like panel with ink outline and a hard cel-shaded shadow.
class ComicPanel extends StatelessWidget {
  /// Creates a comic panel around [child].
  const ComicPanel({
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.backgroundColor,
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
  final Color? backgroundColor;

  /// Outer spacing.
  final EdgeInsetsGeometry margin;

  /// Corner radius in logical pixels.
  final double radius;

  /// Whether to render the hard-offset outline shadow.
  final bool showShadow;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final outline = theme.colorScheme.outline;
    final fill = backgroundColor ?? theme.colorScheme.surface;
    final shadow = theme.brightness == Brightness.dark
        ? const Color(0xFF101410)
        : outline;
    return Container(
      margin: margin,
      padding: padding,
      decoration: BoxDecoration(
        color: fill,
        border: Border.all(
          color: outline,
          width: 2,
        ),
        borderRadius: BorderRadius.circular(radius),
        boxShadow: showShadow
            ? [
                BoxShadow(
                  color: shadow,
                  offset: const Offset(3, 3),
                  blurRadius: 0,
                ),
              ]
            : null,
      ),
      child: Material(type: MaterialType.transparency, child: child),
  );
  }
}

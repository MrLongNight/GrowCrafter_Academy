import 'package:growcrafter_academy/ui/comic/comic_palette.dart';
import 'package:material_ui/material_ui.dart';

/// Pressable comic control with a tactile offset-shadow response.
class ComicButton extends StatefulWidget {
  /// Creates a comic button.
  const ComicButton({
    required this.onPressed,
    required this.child,
    this.backgroundColor = ComicPalette.green,
    this.foregroundColor = ComicPalette.ink,
    this.padding = const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
    this.minimumSize = const Size(
      ComicPalette.minimumTouchSize,
      ComicPalette.minimumTouchSize,
    ),
    super.key,
  });

  /// Action invoked on a completed tap.
  final VoidCallback? onPressed;

  /// Button contents, usually an icon and localized label.
  final Widget child;

  /// Button fill color.
  final Color backgroundColor;

  /// Button content color.
  final Color foregroundColor;

  /// Internal spacing.
  final EdgeInsetsGeometry padding;

  /// Minimum interactive size.
  final Size minimumSize;

  @override
  State<ComicButton> createState() => _ComicButtonState();
}

class _ComicButtonState extends State<ComicButton> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed == value || !mounted) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null;
    return Semantics(
      button: true,
      enabled: enabled,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: enabled ? (_) => _setPressed(true) : null,
        onTapUp: enabled ? (_) => _setPressed(false) : null,
        onTapCancel: enabled ? () => _setPressed(false) : null,
        onTap: widget.onPressed,
        child: Transform.translate(
          offset: Offset(_pressed ? 3 : 0, _pressed ? 3 : 0),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 90),
            curve: Curves.easeOut,
            constraints: BoxConstraints(
              minWidth: widget.minimumSize.width,
              minHeight: widget.minimumSize.height,
            ),
            padding: widget.padding,
            decoration: BoxDecoration(
              color: enabled
                  ? widget.backgroundColor
                  : widget.backgroundColor.withValues(alpha: 0.45),
              border: Border.all(
                color: ComicPalette.ink,
                width: ComicPalette.outlineWidth,
              ),
              borderRadius: BorderRadius.circular(12),
              boxShadow: _pressed || !enabled
                  ? null
                  : const [
                      BoxShadow(
                        color: ComicPalette.ink,
                        offset: ComicPalette.shadowOffset,
                        blurRadius: 0,
                      ),
                    ],
            ),
            child: Center(
              child: DefaultTextStyle(
                style: Theme.of(context).textTheme.labelLarge!.copyWith(
                  color: widget.foregroundColor,
                  fontWeight: FontWeight.w800,
                ),
                child: IconTheme(
                  data: IconThemeData(color: widget.foregroundColor),
                  child: widget.child,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

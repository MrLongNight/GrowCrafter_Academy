import 'package:growcrafter_academy/ui/comic/comic_palette.dart';
import 'package:material_ui/material_ui.dart';

/// Tablet shell used for Academy and written learning content.
class ComicTabletFrame extends StatelessWidget {
  /// Creates a tablet frame.
  const ComicTabletFrame({
    required this.child,
    this.header,
    this.padding = const EdgeInsets.all(16),
    super.key,
  });

  /// Screen content.
  final Widget child;

  /// Optional localized header.
  final Widget? header;

  /// Screen padding.
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => _ComicDeviceFrame(
    child: child,
    header: header,
    padding: padding,
    radius: 26,
    borderWidth: 7,
    backgroundColor: ComicPalette.paperLight,
  );
}

/// Phone shell used for GrowLink, settings and compact status panels.
class ComicPhoneFrame extends StatelessWidget {
  /// Creates a phone frame.
  const ComicPhoneFrame({
    required this.child,
    this.header,
    this.padding = const EdgeInsets.all(12),
    super.key,
  });

  /// Screen content.
  final Widget child;

  /// Optional localized header.
  final Widget? header;

  /// Screen padding.
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => _ComicDeviceFrame(
    child: child,
    header: header,
    padding: padding,
    radius: 32,
    borderWidth: 8,
    backgroundColor: ComicPalette.paperLight,
  );
}

/// Notebook shell used for the in-game journal.
class ComicNotebookFrame extends StatelessWidget {
  /// Creates a notebook frame.
  const ComicNotebookFrame({
    required this.child,
    this.header,
    this.padding = const EdgeInsets.all(18),
    super.key,
  });

  /// Screen content.
  final Widget child;

  /// Optional localized header.
  final Widget? header;

  /// Content spacing.
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => _ComicDeviceFrame(
    child: child,
    header: header,
    padding: padding,
    radius: 14,
    borderWidth: 3,
    backgroundColor: ComicPalette.paper,
  );
}

class _ComicDeviceFrame extends StatelessWidget {
  const _ComicDeviceFrame({
    required this.child,
    required this.header,
    required this.padding,
    required this.radius,
    required this.borderWidth,
    required this.backgroundColor,
  });

  final Widget child;
  final Widget? header;
  final EdgeInsetsGeometry padding;
  final double radius;
  final double borderWidth;
  final Color backgroundColor;

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: ComicPalette.ink,
      borderRadius: BorderRadius.circular(radius),
      boxShadow: const [
        BoxShadow(
          color: ComicPalette.ink,
          offset: ComicPalette.shadowOffset,
          blurRadius: 0,
        ),
      ],
    ),
    padding: EdgeInsets.all(borderWidth),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(radius - borderWidth),
      child: ColoredBox(
        color: backgroundColor,
        child: Padding(
          padding: padding,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (header != null) ...[
                header!,
                const SizedBox(height: 8),
              ],
              child,
            ],
          ),
        ),
      ),
    ),
  );
}

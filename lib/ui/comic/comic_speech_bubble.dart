import 'package:growcrafter_academy/ui/comic/comic_palette.dart';
import 'package:growcrafter_academy/ui/comic/comic_panel.dart';
import 'package:material_ui/material_ui.dart';

/// Direction for the small pointer beneath a speech bubble.
enum ComicBubbleTail { left, right }

/// Character or NPC dialogue in a bordered comic speech bubble.
class ComicSpeechBubble extends StatelessWidget {
  /// Creates a speech bubble with a directional tail.
  const ComicSpeechBubble({
    required this.child,
    this.tail = ComicBubbleTail.left,
    this.backgroundColor = ComicPalette.paperLight,
    this.padding = const EdgeInsets.all(14),
    super.key,
  });

  /// Localized dialogue content.
  final Widget child;

  /// Side on which the tail is aligned.
  final ComicBubbleTail tail;

  /// Bubble fill.
  final Color backgroundColor;

  /// Inner spacing.
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: tail == ComicBubbleTail.left
        ? CrossAxisAlignment.start
        : CrossAxisAlignment.end,
    children: [
      ComicPanel(
        backgroundColor: backgroundColor,
        padding: padding,
        child: child,
      ),
      Padding(
        padding: EdgeInsets.only(
          left: tail == ComicBubbleTail.left ? 18 : 0,
          right: tail == ComicBubbleTail.right ? 18 : 0,
        ),
        child: CustomPaint(
          size: const Size(18, 12),
          painter: _ComicTailPainter(
            fill: backgroundColor,
            outline: ComicPalette.ink,
          ),
        ),
      ),
    ],
  );
}

class _ComicTailPainter extends CustomPainter {
  const _ComicTailPainter({required this.fill, required this.outline});

  final Color fill;
  final Color outline;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(1, 0)
      ..lineTo(size.width - 1, 0)
      ..lineTo(4, size.height - 1)
      ..close();
    canvas.drawPath(
      path,
      Paint()
        ..color = fill
        ..style = PaintingStyle.fill,
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = outline
        ..strokeWidth = ComicPalette.outlineWidth
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke,
    );
  }

  @override
  bool shouldRepaint(_ComicTailPainter oldDelegate) =>
      fill != oldDelegate.fill || outline != oldDelegate.outline;
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:growcrafter_academy/app/game_hud_collapse_provider.dart';
import 'package:material_ui/material_ui.dart';

/// Compact, branded and collapsible shell shared by scene HUD bars.
///
/// Its app-scoped state survives scene replacement; size transitions take
/// 220 milliseconds and use the same easing in every scene. The bottom
/// collapsed state occupies a 36x36 control.
class CollapsibleGameHudBar extends ConsumerWidget {
  /// Creates one collapsible status bar or action dock.
  const CollapsibleGameHudBar({
    required this.isTop,
    required this.expandedChild,
    required this.collapsedChild,
    super.key,
  });

  /// Selects the persisted top or bottom collapse flag.
  final bool isTop;

  /// Contents shown while the bar is expanded.
  final Widget expandedChild;

  /// Compact contents retained while the bar is collapsed.
  final Widget collapsedChild;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(gameHudCollapseProvider);
    final collapsed = isTop
        ? state.isTopHudCollapsed
        : state.isBottomHudCollapsed;
    final brightness = Theme.of(context).brightness;
    final dark = brightness == Brightness.dark;
    final foreground = dark ? const Color(0xFFF4EBDD) : const Color(0xFF2C221E);
    final border = dark ? const Color(0xFF3E4A3E) : const Color(0xFF2C221E);

    return AnimatedSize(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      alignment: isTop ? Alignment.topLeft : Alignment.bottomRight,
      child: Material(
        color: dark ? const Color(0xE01E231E) : const Color(0xFFFAF0E4),
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: border, width: 1.5),
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: dark ? 0.22 : 0.12),
                offset: const Offset(2, 2),
                blurRadius: 2,
              ),
            ],
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: collapsed ? 4 : 8,
              vertical: collapsed ? 4 : 3,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 220),
                    switchInCurve: Curves.easeOutCubic,
                    switchOutCurve: Curves.easeOutCubic,
                    child: collapsed
                        ? KeyedSubtree(
                            key: const ValueKey<String>('collapsed'),
                            child: collapsedChild,
                          )
                        : KeyedSubtree(
                            key: const ValueKey<String>('expanded'),
                            child: expandedChild,
                          ),
                  ),
                ),
                IconButton(
                  key: Key(
                    isTop ? 'game-hud-top-toggle' : 'game-hud-bottom-toggle',
                  ),
                  tooltip: collapsed ? 'HUD ausklappen' : 'HUD einklappen',
                  constraints: const BoxConstraints.tightFor(
                    width: 28,
                    height: 28,
                  ),
                  padding: EdgeInsets.zero,
                  visualDensity: VisualDensity.compact,
                  onPressed: () => isTop
                      ? ref.read(gameHudCollapseProvider.notifier).toggleTop()
                      : ref
                            .read(gameHudCollapseProvider.notifier)
                            .toggleBottom(),
                  icon: Icon(
                    isTop
                        ? (collapsed ? Icons.chevron_right : Icons.chevron_left)
                        : (collapsed ? Icons.menu : Icons.chevron_right),
                    size: 17,
                    color: foreground,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

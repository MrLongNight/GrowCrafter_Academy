import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Persistent collapse preferences shared by every scene HUD.
///
/// These presentation preferences live in the app ProviderScope, not in the
/// player's serialized game save, and default to both bars expanded.
final gameHudCollapseProvider =
    NotifierProvider<GameHudCollapseNotifier, GameHudCollapseState>(
      GameHudCollapseNotifier.new,
    );

/// Immutable visibility state for the two global game HUD bars.
final class GameHudCollapseState {
  /// Creates the default expanded HUD state.
  const GameHudCollapseState({
    this.isTopHudCollapsed = false,
    this.isBottomHudCollapsed = false,
  });

  /// Whether the upper status bar is collapsed.
  final bool isTopHudCollapsed;

  /// Whether the lower action dock is collapsed.
  final bool isBottomHudCollapsed;

  /// Returns a copy with selected collapse flags replaced.
  GameHudCollapseState copyWith({
    bool? isTopHudCollapsed,
    bool? isBottomHudCollapsed,
  }) => GameHudCollapseState(
    isTopHudCollapsed: isTopHudCollapsed ?? this.isTopHudCollapsed,
    isBottomHudCollapsed:
        isBottomHudCollapsed ?? this.isBottomHudCollapsed,
  );
}

/// Owns HUD collapse preferences for the lifetime of the app ProviderScope.
final class GameHudCollapseNotifier extends Notifier<GameHudCollapseState> {
  @override
  GameHudCollapseState build() => const GameHudCollapseState();

  /// Toggles the top-left status HUD.
  void toggleTop() {
    state = state.copyWith(isTopHudCollapsed: !state.isTopHudCollapsed);
  }

  /// Toggles the bottom-right action dock.
  void toggleBottom() {
    state = state.copyWith(isBottomHudCollapsed: !state.isBottomHudCollapsed);
  }
}

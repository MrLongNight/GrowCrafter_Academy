import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/game/collapsible_game_hud_bar.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('HUD bars collapse and expand with expanded defaults', (
    tester,
  ) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                CollapsibleGameHudBar(
                  isTop: true,
                  expandedChild: Text('Top expanded'),
                  collapsedChild: Text('Top collapsed'),
                ),
                CollapsibleGameHudBar(
                  isTop: false,
                  expandedChild: Text('Bottom expanded'),
                  collapsedChild: SizedBox.shrink(),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    expect(find.text('Top expanded'), findsOneWidget);
    expect(find.text('Bottom expanded'), findsOneWidget);
    expect(find.text('Top collapsed'), findsNothing);
    expect(find.byKey(const Key('game-hud-top-toggle')), findsOneWidget);
    expect(find.byKey(const Key('game-hud-bottom-toggle')), findsOneWidget);

    await tester.tap(find.byKey(const Key('game-hud-top-toggle')));
    await tester.pumpAndSettle();
    expect(find.text('Top collapsed'), findsOneWidget);
    expect(find.text('Bottom expanded'), findsOneWidget);

    await tester.tap(find.byKey(const Key('game-hud-bottom-toggle')));
    await tester.pumpAndSettle();
    expect(find.text('Top collapsed'), findsOneWidget);
    expect(find.text('Bottom expanded'), findsNothing);

    await tester.tap(find.byKey(const Key('game-hud-top-toggle')));
    await tester.pumpAndSettle();
    expect(find.text('Top expanded'), findsOneWidget);
  });
}

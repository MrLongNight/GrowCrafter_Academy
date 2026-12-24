import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/game/asset_registry.dart';
import 'package:growcrafter_academy/game/scene_manager.dart';
import 'package:growcrafter_academy/ui/game/scene_transition_screen.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  for (final scene in [SceneId.s05Stadtstrasse01, SceneId.s06Stadtstrasse02]) {
    testWidgets(
      '${scene.folderName} transition shows the walker for 5s and scene for 7s',
      (tester) async {
        var completed = false;
        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              home: SceneTransitionScreen(
                registry: AssetRegistry.empty,
                scene: scene,
                onComplete: () => completed = true,
              ),
            ),
          ),
        );

        final walkerPosition = find.byKey(
          const Key('scene-transition-walker-position'),
        );
        expect(walkerPosition, findsOneWidget);

        await tester.pump(const Duration(milliseconds: 2500));
        final halfwayAlignment =
            tester.widget<Align>(walkerPosition).alignment as Alignment;
        expect(halfwayAlignment.x, closeTo(0, 0.08));
        expect(completed, isFalse);

        await tester.pump(const Duration(milliseconds: 2500));
        final arrivedAlignment =
            tester.widget<Align>(walkerPosition).alignment as Alignment;
        expect(arrivedAlignment.x, closeTo(1.15, 0.001));
        expect(completed, isFalse);
        expect(
          find.byKey(const Key('scene-transition-screen')),
          findsOneWidget,
        );

        await tester.pump(const Duration(milliseconds: 1999));
        expect(completed, isFalse);
        await tester.pump(const Duration(milliseconds: 2));
        expect(completed, isTrue);
        expect(tester.takeException(), isNull);
      },
    );
  }
}

import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/game/character/flutter_scene_character_view.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('resolveTexturedGlbClipName maps gameplay actions to UAL clips', () {
    expect(resolveTexturedGlbClipName('idle'), 'Idle_Loop');
    expect(resolveTexturedGlbClipName('walk'), 'Walk_Loop');
    expect(resolveTexturedGlbClipName('jog'), 'Jog_Fwd_Loop');
    expect(resolveTexturedGlbClipName('interact'), 'Interact');
    expect(resolveTexturedGlbClipName('water_plant'), 'PickUp_Table');
    expect(resolveTexturedGlbClipName('harvest'), 'Fixing_Kneeling');
    expect(resolveTexturedGlbClipName('unknown_action'), 'Idle_Loop');
    expect(
      texturedCharacterGlbAssetPath,
      'game_assets/runtime/characters/C01_textured/c01_trellis2_v1.glb',
    );
  });

  testWidgets('FlutterSceneCharacterView renders fallback in headless tests', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: FlutterSceneCharacterView(
            animationActionId: 'walk',
            yawDegrees: 45,
            fallback: SizedBox(key: Key('character-fallback-marker')),
          ),
        ),
      ),
    );

    expect(find.byKey(const Key('character-fallback-marker')), findsOneWidget);
    expect(find.byKey(const Key('c01-textured-3d-scene')), findsNothing);
  });
}

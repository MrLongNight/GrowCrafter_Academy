import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/app/audio_service.dart';
import 'package:growcrafter_academy/game/scene_manager.dart';
import 'package:growcrafter_academy/game/character/character_wardrobe_models.dart';
import 'package:growcrafter_academy/ui/game/world_stage_screen.dart';
import 'package:growcrafter_academy/game/character/modular_3d_character_sprite.dart';
import 'package:growcrafter_academy/game/gameplay_interaction.dart';
import 'package:growcrafter_academy/game/walker_character.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('S03 doors use calibrated cleanplate hit areas', () {
    expect(
      s03BedroomDoorBounds,
      const Rect.fromLTRB(0.863, 0.210, 0.955, 0.895),
    );
    expect(
      s03BalconyDoorBounds,
      const Rect.fromLTRB(0.125, 0.245, 0.402, 0.790),
    );
  });

  test('footstep material mapping only uses confirmed scene surfaces', () {
    expect(footstepCueForScene(SceneId.s01Growshop), AudioCue.footstepWood);
    expect(
      footstepCueForScene(SceneId.s05Stadtstrasse01),
      AudioCue.footstepConcrete,
    );
    expect(
      footstepCueForScene(SceneId.s06Stadtstrasse02),
      AudioCue.footstepConcrete,
    );
    for (final scene in [
      SceneId.s02Seedshop,
      SceneId.s03Wohnzimmer,
      SceneId.s04SchlafzimmerGrowzelt,
      SceneId.s07Balkon,
      SceneId.s08Stadtpark,
      SceneId.s09JobLager,
      SceneId.s10Entsorgung,
    ]) {
      expect(footstepCueForScene(scene), isNull, reason: scene.folderName);
    }
  });

  // Keep the event catalog aligned with all currently shipped world hotspots.
  test('world hotspot catalog covers every current MVP hotspot', () {
    const hotspotIds = [
      'tablet-academy',
      'notebook-journal',
      'bedroom-door',
      'apartment-door',
      'start-shift',
      'dispose-surplus',
    ];
    expect(GameplayInteractionCatalog.worldHotspotIds, containsAll(hotspotIds));
    for (final hotspotId in hotspotIds) {
      final interaction = GameplayInteractionCatalog.forHotspotId(hotspotId);
      expect(interaction, isNotNull);
      expect(interaction!.targetId, hotspotId);
      expect(interaction.isValid, isTrue);
    }
  });

  testWidgets('emits discrete footsteps during movement only', (tester) async {
    var footsteps = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 640,
            height: 360,
            child: WalkerCharacter(
              walkDuration: const Duration(milliseconds: 400),
              onFootstep: () => footsteps++,
              child: const ColoredBox(color: Colors.white),
            ),
          ),
        ),
      ),
    );

    await tester.tapAt(const Offset(160, 310));
    await tester.pump(const Duration(milliseconds: 60));
    final duringWalk = footsteps;
    await tester.pump(const Duration(milliseconds: 400));

    expect(duringWalk, greaterThan(0));
    expect(footsteps, greaterThan(duringWalk));
    final afterWalk = footsteps;
    await tester.pump(const Duration(milliseconds: 300));
    expect(footsteps, afterWalk);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a hotspot callback fires only after arrival', (tester) async {
    var arrived = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 640,
            height: 360,
            child: WalkerCharacter(
              walkDuration: const Duration(milliseconds: 300),
              hotspots: [
                WalkerHotspot(
                  id: 'door',
                  bounds: const Rect.fromLTWH(0.75, 0.65, 0.15, 0.25),
                  destination: const Offset(0.80, 0.88),
                  label: 'Door',
                  onArrive: () => arrived = true,
                ),
              ],
              child: const ColoredBox(color: Colors.white),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byKey(const ValueKey<String>('walker-hotspot-door')));
    expect(arrived, isFalse);
    await tester.pump(const Duration(milliseconds: 30));
    expect(arrived, isFalse);
    await tester.pump(const Duration(milliseconds: 200));
    expect(arrived, isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'gameplay interaction metadata is dispatched only after arrival',
    (tester) async {
      final events = <String>[];
      GameplayInteraction? dispatched;
      var actionCount = 0;
      const interaction = GameplayInteraction(
        actionId: 'world.open_grow_room',
        targetId: 'bedroom-door',
        sceneId: 'S03_wohnzimmer',
        requirementIds: ['player.at_home'],
        audioEventId: 'door.open',
        characterAnimationActionId: 'inspect',
      );
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 640,
              height: 360,
              child: WalkerCharacter(
                walkDuration: const Duration(milliseconds: 300),
                onInteraction: (event) {
                  events.add(event.actionId);
                  dispatched = event;
                  return true;
                },
                hotspots: [
                  WalkerHotspot(
                    id: 'bedroom-door',
                    bounds: const Rect.fromLTWH(0.75, 0.65, 0.15, 0.25),
                    destination: const Offset(0.80, 0.88),
                    label: 'Bedroom',
                    interaction: interaction,
                    onArrive: () => actionCount++,
                  ),
                ],
                child: const ColoredBox(color: Colors.white),
              ),
            ),
          ),
        ),
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('walker-hotspot-bedroom-door')),
      );
      await tester.pump(const Duration(milliseconds: 30));
      expect(events, isEmpty);
      expect(actionCount, 0);
      await tester.pump(const Duration(milliseconds: 400));
      expect(events, ['world.open_grow_room']);
      expect(actionCount, 1);
      expect(dispatched?.sceneId, 'S03_wohnzimmer');
      expect(dispatched?.targetId, 'bedroom-door');
      final character = tester.widget<Modular3DCharacterSprite>(
        find.byType(Modular3DCharacterSprite),
      );
      expect(character.animationActionId, 'inspect');
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('blocked gameplay interaction never runs its action callback', (
    tester,
  ) async {
    var blocked = false;
    var actionCount = 0;
    const interaction = GameplayInteraction(
      actionId: 'job.start_shift',
      targetId: 'start-shift',
      sceneId: 'S09_job_lager',
      requirementIds: ['job.unlocked'],
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 640,
            height: 360,
            child: WalkerCharacter(
              walkDuration: const Duration(milliseconds: 300),
              onInteraction: (_) => false,
              onInteractionBlocked: (_) => blocked = true,
              hotspots: [
                WalkerHotspot(
                  id: 'start-shift',
                  bounds: const Rect.fromLTWH(0.75, 0.65, 0.15, 0.25),
                  destination: const Offset(0.80, 0.88),
                  label: 'Start shift',
                  interaction: interaction,
                  onArrive: () => actionCount++,
                ),
              ],
              child: const ColoredBox(color: Colors.white),
            ),
          ),
        ),
      ),
    );
    await tester.tap(
      find.byKey(const ValueKey<String>('walker-hotspot-start-shift')),
    );
    await tester.pump(const Duration(milliseconds: 30));
    await tester.pump(const Duration(milliseconds: 400));
    expect(blocked, isTrue);
    expect(actionCount, 0);
    expect(tester.takeException(), isNull);
  });

  testWidgets('floor movement cancels a pending hotspot action', (
    tester,
  ) async {
    var actionCount = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 640,
            height: 360,
            child: WalkerCharacter(
              walkDuration: const Duration(milliseconds: 300),
              hotspots: [
                WalkerHotspot(
                  id: 'door',
                  bounds: const Rect.fromLTWH(0.75, 0.65, 0.15, 0.25),
                  destination: const Offset(0.80, 0.88),
                  label: 'Door',
                  onArrive: () => actionCount++,
                ),
              ],
              child: const ColoredBox(color: Colors.white),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byKey(const ValueKey<String>('walker-hotspot-door')));
    await tester.pump(const Duration(milliseconds: 40));
    await tester.tapAt(const Offset(160, 310));
    await tester.pump(const Duration(seconds: 1));
    expect(actionCount, 0);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'rapid repeated hotspot taps execute only the latest pending action once',
    (tester) async {
      var actionCount = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 640,
              height: 360,
              child: WalkerCharacter(
                walkDuration: const Duration(milliseconds: 300),
                hotspots: [
                  WalkerHotspot(
                    id: 'door',
                    bounds: const Rect.fromLTWH(0.75, 0.65, 0.15, 0.25),
                    destination: const Offset(0.80, 0.88),
                    label: 'Door',
                    onArrive: () => actionCount++,
                  ),
                ],
                child: const ColoredBox(color: Colors.white),
              ),
            ),
          ),
        ),
      );
      final hotspot = find.byKey(const ValueKey<String>('walker-hotspot-door'));
      await tester.tap(hotspot);
      await tester.pump(const Duration(milliseconds: 40));
      await tester.tap(hotspot);
      await tester.pump(const Duration(milliseconds: 30));
      await tester.pump(const Duration(seconds: 1));
      expect(actionCount, 1);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('plays a short talking-idle gesture after floor movement', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 640,
            height: 360,
            child: WalkerCharacter(
              walkDuration: Duration(milliseconds: 200),
              child: ColoredBox(color: Colors.white),
            ),
          ),
        ),
      ),
    );
    await tester.tapAt(const Offset(160, 310));
    // Start the ticker on its first frame before advancing simulated time.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    var sprite = tester.widget<Modular3DCharacterSprite>(
      find.byType(Modular3DCharacterSprite),
    );
    expect(sprite.animationActionId, 'idle_talking');

    await tester.pump(const Duration(milliseconds: 1700));
    sprite = tester.widget<Modular3DCharacterSprite>(
      find.byType(Modular3DCharacterSprite),
    );
    expect(sprite.animationActionId, 'idle');
    expect(tester.takeException(), isNull);
  });

  testWidgets('floor taps do not trigger an action without a hotspot', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 640,
            height: 360,
            child: WalkerCharacter(child: ColoredBox(color: Colors.white)),
          ),
        ),
      ),
    );
    await tester.tapAt(const Offset(160, 310));
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(WalkerCharacter), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('control modes show only relevant movement affordances', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 640,
            height: 360,
            child: WalkerCharacter(
              controlMode: PlayerControlMode.clickToActionOnly,
              child: ColoredBox(color: Colors.white),
            ),
          ),
        ),
      ),
    );
    await tester.tapAt(const Offset(160, 310));
    await tester.pump(const Duration(milliseconds: 80));
    expect(find.byKey(const Key('walker-target-indicator')), findsNothing);

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 640,
            height: 360,
            child: WalkerCharacter(
              controlMode: PlayerControlMode.hybridTap,
              child: ColoredBox(color: Colors.white),
            ),
          ),
        ),
      ),
    );
    await tester.tapAt(const Offset(160, 310));
    await tester.pump(const Duration(milliseconds: 80));
    expect(find.byKey(const Key('walker-target-indicator')), findsOneWidget);

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 640,
            height: 360,
            child: WalkerCharacter(
              controlMode: PlayerControlMode.floatingJoystick,
              child: ColoredBox(color: Colors.white),
            ),
          ),
        ),
      ),
    );
    final stage = find.byKey(const Key('walker-character-stack'));
    final gesture = await tester.startGesture(tester.getCenter(stage));
    await tester.pump(const Duration(milliseconds: 60));
    await gesture.moveBy(const Offset(24, 8));
    await tester.pump(const Duration(milliseconds: 60));
    expect(find.byKey(const Key('walker-floating-joystick')), findsOneWidget);
    expect(find.byKey(const Key('walker-target-indicator')), findsNothing);
    await gesture.up();
    await tester.pump();
    expect(tester.takeException(), isNull);
  });
}

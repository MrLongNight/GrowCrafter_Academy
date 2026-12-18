import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/game/c01_character_sprite.dart';
import 'package:growcrafter_academy/game/gameplay_interaction.dart';
import 'package:growcrafter_academy/game/walker_character.dart';
import 'package:material_ui/material_ui.dart';

void main() {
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
    expect(
      GameplayInteractionCatalog.worldHotspotIds,
      containsAll(hotspotIds),
    );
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
              child: const ColoredBox(color: Colors.white),
              hotspots: [
                WalkerHotspot(
                  id: 'door',
                  bounds: const Rect.fromLTWH(0.75, 0.65, 0.15, 0.25),
                  destination: const Offset(0.80, 0.88),
                  label: 'Door',
                  onArrive: () => arrived = true,
                ),
              ],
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
      var actionCount = 0;
      final interaction = GameplayInteraction(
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
                  return true;
                },
                child: const ColoredBox(color: Colors.white),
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
              ),
            ),
          ),
        ),
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('walker-hotspot-bedroom-door')),
      );
      expect(events, isEmpty);
      expect(actionCount, 0);
      await tester.pump(const Duration(milliseconds: 400));
      expect(events, ['world.open_grow_room']);
      expect(actionCount, 1);
      final character = tester.state<C01CharacterSpriteState>(
        find.byType(C01CharacterSprite),
      );
      expect(character.activeActionContext?.sceneId, 'S03_wohnzimmer');
      expect(character.activeActionContext?.targetId, 'bedroom-door');
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('blocked gameplay interaction never runs its action callback', (
    tester,
  ) async {
    var blocked = false;
    var actionCount = 0;
    final interaction = GameplayInteraction(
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
              child: const ColoredBox(color: Colors.white),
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
            ),
          ),
        ),
      ),
    );
    await tester.tap(
      find.byKey(const ValueKey<String>('walker-hotspot-start-shift')),
    );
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
              child: const ColoredBox(color: Colors.white),
              hotspots: [
                WalkerHotspot(
                  id: 'door',
                  bounds: const Rect.fromLTWH(0.75, 0.65, 0.15, 0.25),
                  destination: const Offset(0.80, 0.88),
                  label: 'Door',
                  onArrive: () => actionCount++,
                ),
              ],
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
                child: const ColoredBox(color: Colors.white),
                hotspots: [
                  WalkerHotspot(
                    id: 'door',
                    bounds: const Rect.fromLTWH(0.75, 0.65, 0.15, 0.25),
                    destination: const Offset(0.80, 0.88),
                    label: 'Door',
                    onArrive: () => actionCount++,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      final hotspot = find.byKey(const ValueKey<String>('walker-hotspot-door'));
      await tester.tap(hotspot);
      await tester.pump(const Duration(milliseconds: 40));
      await tester.tap(hotspot);
      await tester.pump(const Duration(seconds: 1));
      expect(actionCount, 1);
      final character = tester.state<C01CharacterSpriteState>(
        find.byType(C01CharacterSprite),
      );
      expect(character.activeActionContext?.sceneId, 'S03_wohnzimmer');
      expect(character.activeActionContext?.targetId, 'bedroom-door');
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('floor taps move the comic placeholder without an action', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 640,
            height: 360,
            child: WalkerCharacter(
              child: const ColoredBox(color: Colors.white),
            ),
          ),
        ),
      ),
    );
    await tester.tapAt(const Offset(160, 310));
    await tester.pump(const Duration(milliseconds: 80));
    expect(find.byKey(const Key('c01-character-modular-rig')), findsOneWidget);
    expect(find.byKey(const Key('c01-left-upper-arm')), findsOneWidget);
    expect(find.byKey(const Key('c01-right-lower-leg')), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 800));
    expect(find.byKey(const Key('c01-character-modular-rig')), findsOneWidget);
    expect(find.byType(WalkerCharacter), findsOneWidget);
    expect(find.byType(C01CharacterSprite), findsOneWidget);
    expect(find.byKey(const Key('c01-walker-character')), findsOneWidget);
    expect(
      tester.getSize(find.byKey(const Key('c01-walker-character'))).height,
      greaterThan(140),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('C01 assembles the approved body parts into one modular rig', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 300,
            height: 600,
            child: C01CharacterSprite(),
          ),
        ),
      ),
    );

    expect(find.byKey(const Key('c01-character-modular-rig')), findsOneWidget);
    for (final part in [
      'c01-head',
      'c01-eyes-neutral',
      'c01-mouth-smile',
      'c01-torso',
      'c01-trousers',
      'c01-left-upper-leg',
      'c01-right-upper-leg',
      'c01-left-upper-arm',
      'c01-right-upper-arm',
      'c01-left-forearm',
      'c01-right-forearm',
      'c01-left-lower-leg',
      'c01-right-lower-leg',
      'c01-left-shoe',
      'c01-right-shoe',
      'c01-left-hand',
      'c01-right-hand',
    ]) {
      expect(find.byKey(ValueKey<String>(part)), findsOneWidget, reason: part);
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('C01 uses the same modular rig for idle and walking', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: C01CharacterSprite(idleAnimation: true),
        ),
      ),
    );
    expect(find.byKey(const Key('c01-character-idle-animation')), findsOneWidget);
    expect(find.byKey(const Key('c01-character-modular-rig')), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 350));
    expect(find.byKey(const Key('c01-character-idle-animation')), findsOneWidget);
    expect(find.byKey(const Key('c01-left-upper-arm')), findsOneWidget);

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: C01CharacterSprite(walking: true, walkPhase: 1.2),
        ),
      ),
    );
    expect(find.byKey(const Key('c01-character-idle-animation')), findsNothing);
    expect(find.byKey(const Key('c01-character-modular-rig')), findsOneWidget);
    expect(find.byKey(const Key('c01-left-upper-arm')), findsOneWidget);
    expect(find.byKey(const Key('c01-right-lower-leg')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('C01 respects the system reduced-motion setting', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(disableAnimations: true),
          child: Scaffold(
            body: C01CharacterSprite(
              idleAnimation: true,
              walking: true,
              walkPhase: 1.0,
            ),
          ),
        ),
      ),
    );

    expect(find.byKey(const Key('c01-character-modular-rig')), findsOneWidget);
    expect(find.byKey(const Key('c01-character-idle-animation')), findsNothing);
    await tester.pump(const Duration(seconds: 3));
    expect(tester.takeException(), isNull);
  });
}

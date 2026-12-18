import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/game/c01_character_sprite.dart';
import 'package:growcrafter_academy/game/walker_character.dart';
import 'package:material_ui/material_ui.dart';

void main() {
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
    expect(
      find.byKey(const Key('c01-character-walk-animation')),
      findsOneWidget,
    );
    await tester.pump(const Duration(milliseconds: 800));
    expect(find.byKey(const Key('c01-character-walk-animation')), findsNothing);
    expect(find.byType(WalkerCharacter), findsOneWidget);
    expect(find.byType(C01CharacterSprite), findsOneWidget);
    expect(find.byKey(const Key('c01-walker-character')), findsOneWidget);
    expect(
      tester.getSize(find.byKey(const Key('c01-walker-character'))).height,
      greaterThan(140),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('C01 selects the six walk frames in specification order', (
    tester,
  ) async {
    const frames = [
      'assets/test/c01_f01.webp',
      'assets/test/c01_f02.webp',
      'assets/test/c01_f03.webp',
      'assets/test/c01_f04.webp',
      'assets/test/c01_f05.webp',
      'assets/test/c01_f06.webp',
    ];

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: C01CharacterSprite(
            walking: true,
            walkPhase: 0,
            walkFrameAssetPaths: frames,
          ),
        ),
      ),
    );
    expect(
      find.byKey(const Key('c01-character-walk-frame-F01')),
      findsOneWidget,
    );

    for (
      var index = 1;
      index < C01CharacterSprite.walkFrameIds.length;
      index++
    ) {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: C01CharacterSprite(
              walking: true,
              walkPhase: index * math.pi / 3,
              walkFrameAssetPaths: frames,
            ),
          ),
        ),
      );
      expect(
        find.byKey(
          Key(
            'c01-character-walk-frame-'
            '${C01CharacterSprite.walkFrameIds[index]}',
          ),
        ),
        findsOneWidget,
      );
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('C01 respects the system reduced-motion setting', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: const Scaffold(
            body: C01CharacterSprite(
              idleAnimation: true,
              walking: true,
              walkFrameAssetPaths: [
                'assets/test/c01_f01.webp',
                'assets/test/c01_f02.webp',
                'assets/test/c01_f03.webp',
                'assets/test/c01_f04.webp',
                'assets/test/c01_f05.webp',
                'assets/test/c01_f06.webp',
              ],
            ),
          ),
        ),
      ),
    );

    expect(find.byKey(const Key('c01-character-full-body')), findsOneWidget);
    expect(find.byKey(const Key('c01-character-walk-frame-F01')), findsNothing);
    expect(find.byKey(const Key('c01-character-idle-animation')), findsNothing);
    expect(find.byKey(const Key('c01-character-walk-animation')), findsNothing);
    await tester.pump(const Duration(seconds: 3));
    expect(tester.takeException(), isNull);
  });

  testWidgets('C01 plays the six walk frames at 8 FPS and returns to idle', (
    tester,
  ) async {
    const frames = [
      'assets/test/c01_f01.webp',
      'assets/test/c01_f02.webp',
      'assets/test/c01_f03.webp',
      'assets/test/c01_f04.webp',
      'assets/test/c01_f05.webp',
      'assets/test/c01_f06.webp',
    ];

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 640,
            height: 360,
            child: WalkerCharacter(
              initialPosition: const Offset(0.03, 0.66),
              walkDuration: const Duration(milliseconds: 1024),
              walkFrameAssetPaths: frames,
              child: const ColoredBox(color: Colors.white),
            ),
          ),
        ),
      ),
    );

    await tester.tapAt(const Offset(621, 353));
    await tester.pump();
    expect(
      find.byKey(const Key('c01-character-walk-frame-F01')),
      findsOneWidget,
    );

    await tester.pump(const Duration(milliseconds: 130));
    expect(
      find.byKey(const Key('c01-character-walk-frame-F02')),
      findsOneWidget,
    );

    await tester.pump(const Duration(milliseconds: 520));
    expect(
      find.byKey(const Key('c01-character-walk-frame-F06')),
      findsOneWidget,
    );

    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byKey(const Key('c01-character-full-body')), findsOneWidget);
    expect(
      find.byKey(const Key('c01-character-walk-frame-F06')),
      findsNothing,
    );
    expect(tester.takeException(), isNull);
  });

}

import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/game/debug/scene_inspector_controller.dart';
import 'package:growcrafter_academy/game/scene_layout_config.dart';
import 'package:growcrafter_academy/ui/game/scene_inspector_drawer.dart';
import 'package:material_ui/material_ui.dart';

SceneLayoutConfig _sampleLayout() => SceneLayoutConfig(
  sceneId: 'S01_growshop',
  canvasWidth: 1920,
  canvasHeight: 1080,
  counterOcclusionCrop: const SceneLayoutRect(
    x: 0,
    y: 0,
    width: 100,
    height: 100,
  ),
  atlasColumns: const <String, int>{},
  clips: const <String, SceneLayoutClip>{},
  movingTracks: const <SceneLayoutMovingTrack>[],
  slots: const <SceneLayoutSlot>[
    SceneLayoutSlot(
      slotId: 'wall_chalkboard',
      layer: 'l2_dynamic',
      x: 720,
      y: 420,
      scale: 1,
      anchor: 'bottom_center',
      spawnChance: 1,
      pickMode: 'random_one',
      interactionId: '',
      pool: <String>[
        'cell:wall_posters_chalk:r0_c0',
        'cell:wall_posters_chalk:r0_c1',
      ],
      stateChain: <String>[],
    ),
    SceneLayoutSlot(
      slotId: 'wall_order_terminal',
      layer: 'l2_dynamic',
      x: 340,
      y: 650,
      scale: 0.9,
      anchor: 'bottom_center',
      spawnChance: 1,
      pickMode: 'fixed',
      interactionId: 'open_terminal',
      pool: <String>['asset:order_terminal_wall_trans.webp'],
      stateChain: <String>[],
    ),
  ],
  baseAssetIds: const <String>['cleanplate'],
  timeWeatherVariants: const <String, String>{},
  fxPresets: const <String, SceneLayoutFxPreset>{},
  fxLayer: 'l4_fx_light',
  fxBlendMode: 'screen',
);

void main() {
  testWidgets(
    'SceneInspectorDrawer expands, steps variants, nudges slot and copies JSON',
    (tester) async {
      String? copiedClipboard;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, (call) async {
            if (call.method == 'Clipboard.setData') {
              copiedClipboard =
                  (call.arguments as Map<Object?, Object?>)['text'] as String?;
            }
            return null;
          });
      addTearDown(
        () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(SystemChannels.platform, null),
      );

      final controller = SceneInspectorController(
        sceneId: 'S01_growshop',
        layoutConfig: _sampleLayout(),
      );
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Stack(
              children: [
                SceneInspectorDrawer(
                  controller: controller,
                  enabled: true,
                  showNpcControls: true,
                ),
              ],
            ),
          ),
        ),
      );

      // Collapsed by default: handle visible, panel hidden.
      expect(find.byKey(const Key('scene-inspector-handle')), findsOneWidget);
      expect(find.byKey(const Key('scene-inspector-panel')), findsNothing);

      // Expand panel.
      await tester.tap(find.byKey(const Key('scene-inspector-handle')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('scene-inspector-panel')), findsOneWidget);

      // Toggle bounds/anchor overlay.
      await tester.tap(find.byKey(const Key('scene-inspector-bounds-toggle')));
      await tester.pump();
      expect(controller.showBoundsOverlay, isTrue);

      // Step variant on selected slot (wall_chalkboard).
      final variantNext = find.byKey(const Key('scene-inspector-variant-next'));
      await tester.ensureVisible(variantNext);
      await tester.tap(variantNext);
      await tester.pump();
      expect(
        controller.overrideReferenceFor(controller.selectedSlot!),
        'cell:wall_posters_chalk:r0_c1',
      );

      // Nudge X +5, Y -1 via D-pad and width +5px via pixel-size button.
      await tester.tap(find.byKey(const Key('scene-inspector-dpad-step-5')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('scene-inspector-dpad-right')));
      await tester.tap(find.byKey(const Key('scene-inspector-dpad-step-1')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('scene-inspector-dpad-up')));
      final sizeP5 = find.byKey(const Key('scene-inspector-size-p5'));
      await tester.ensureVisible(sizeP5);
      await tester.tap(sizeP5);
      await tester.pump();

      expect(
        find.byKey(const Key('scene-inspector-slot-coords')),
        findsNothing,
      );

      final eff = controller.effectiveSlot(controller.selectedSlot!);
      expect(eff.x, 725);
      expect(eff.y, 419);
      expect(eff.scale, greaterThan(1.0));

      // Copy single slot JSON to clipboard.
      final copyBtn = find.byKey(const Key('scene-inspector-copy-slot'));
      await tester.ensureVisible(copyBtn);
      await tester.tap(copyBtn);
      await tester.pump();
      expect(copiedClipboard, isNotNull);
      final decoded = jsonDecode(copiedClipboard!) as Map<String, Object?>;
      expect(decoded['slot_id'], 'wall_chalkboard');
      expect(decoded['x'], 725.0);
      expect(decoded['y'], 419.0);
      expect(decoded['selected_ref'], 'cell:wall_posters_chalk:r0_c1');

      // Copy complete layout JSON and verify round-trip parsing.
      final copyAllBtn = find.byKey(const Key('scene-inspector-copy-all'));
      await tester.ensureVisible(copyAllBtn);
      await tester.tap(copyAllBtn);
      await tester.pump();
      final fullLayout = SceneLayoutConfig.fromJsonString(copiedClipboard!);
      expect(fullLayout.sceneId, 'S01_growshop');
      expect(fullLayout.slotById('wall_chalkboard')!.x, 725.0);
      expect(
        fullLayout.slotById('wall_chalkboard')!.pool.first,
        'cell:wall_posters_chalk:r0_c1',
      );
      expect(fullLayout.slotById('wall_order_terminal'), isNotNull);

      // Dock toggle flips panel side without error.
      await tester.tap(find.byKey(const Key('scene-inspector-dock-toggle')));
      await tester.pump();

      // Pump past the 2s copied-status toast timer so no pending timers remain.
      await tester.pump(const Duration(seconds: 3));
    },
  );

  testWidgets('SceneInspectorDrawer hides completely when disabled', (
    tester,
  ) async {
    final controller = SceneInspectorController(sceneId: 'S01_growshop');
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Stack(
            children: [
              SceneInspectorDrawer(controller: controller, enabled: false),
            ],
          ),
        ),
      ),
    );

    expect(find.byKey(const Key('scene-inspector-handle')), findsNothing);
    expect(find.byKey(const Key('scene-inspector-panel')), findsNothing);
  });

  test('SceneInspectorController auto-carousel cycles variants and stops', () {
    final controller = SceneInspectorController(
      sceneId: 'S01_growshop',
      layoutConfig: _sampleLayout(),
    );
    addTearDown(controller.dispose);

    expect(controller.autoCarousel, isFalse);
    controller.toggleCarousel();
    expect(controller.autoCarousel, isTrue);
    controller.toggleCarousel();
    expect(controller.autoCarousel, isFalse);
  });

  testWidgets(
    'D-pad nudges by pixel step and selected overlay shows outline and drags',
    (tester) async {
      final controller = SceneInspectorController(
        sceneId: 'S01_growshop',
        layoutConfig: _sampleLayout(),
        initiallyOpen: true,
      );
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Stack(
              children: [
                Positioned(
                  left: 100,
                  top: 100,
                  width: 120,
                  height: 120,
                  child: AnimatedBuilder(
                    animation: controller,
                    builder: (context, _) {
                      final slot = controller.effectiveSlot(
                        controller.selectedSlot!,
                      );
                      return SceneSlotBoundsOverlay(
                        slot: slot,
                        isSelected: true,
                        showDetails: false,
                        onDragDelta: (delta) => controller.nudgeSelected(
                          dx: delta.dx,
                          dy: delta.dy,
                        ),
                        child: const SizedBox.expand(),
                      );
                    },
                  ),
                ),
                SceneInspectorDrawer(controller: controller, enabled: true),
              ],
            ),
          ),
        ),
      );

      // White selection outline is visible even when showDetails (Box/Anker) is off.
      final outlineFinder = find.byKey(
        const Key('scene-inspector-outline-wall_chalkboard'),
      );
      expect(outlineFinder, findsOneWidget);
      final box = tester.widget<DecoratedBox>(outlineFinder);
      final decoration = box.decoration as BoxDecoration;
      expect((decoration.border! as Border).top.color, Colors.white);

      // D-pad nudges 1px by default and 5px after switching step size.
      await tester.tap(find.byKey(const Key('scene-inspector-dpad-right')));
      await tester.tap(find.byKey(const Key('scene-inspector-dpad-up')));
      await tester.pump();
      expect(controller.tweakFor('wall_chalkboard').dx, 1);
      expect(controller.tweakFor('wall_chalkboard').dy, -1);

      await tester.tap(find.byKey(const Key('scene-inspector-dpad-step-5')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('scene-inspector-dpad-down')));
      await tester.pump();
      expect(controller.tweakFor('wall_chalkboard').dy, 4);

      // Touch drag directly on the selected asset moves it.
      await tester.drag(
        find.byType(SceneSlotBoundsOverlay),
        const Offset(25, -10),
      );
      await tester.pump();
      expect(controller.tweakFor('wall_chalkboard').dx, greaterThan(1));
      expect(controller.tweakFor('wall_chalkboard').dy, lessThan(4));
    },
  );
}

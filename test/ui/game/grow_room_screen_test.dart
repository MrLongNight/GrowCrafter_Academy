import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/app/audio_service.dart';
import 'package:growcrafter_academy/app/game_session.dart';
import 'package:growcrafter_academy/core/jobs/job_def.dart';
import 'package:growcrafter_academy/core/random/seeded_rng.dart';
import 'package:growcrafter_academy/core/sim/equipment_setup.dart';
import 'package:growcrafter_academy/core/sim/plant_state.dart';
import 'package:growcrafter_academy/core/state/game_state.dart';
import 'package:growcrafter_academy/core/time/clock.dart';
import 'package:growcrafter_academy/l10n/generated/app_localizations.dart';
import 'package:growcrafter_academy/ui/game/grow_room_screen.dart';
import 'package:material_ui/material_ui.dart';

// Shift-boundary behavior uses an injected deterministic clock.
void main() {
  Future<ProviderContainer> pumpGrowRoom(
    WidgetTester tester, {
    String? jobId,
    JobDef? currentJob,
    Duration Function(DateTime utcInstant)? utcOffsetFor,
    DateTime? nowUtc,
    VoidCallback? onHapticFeedback,
    ValueChanged<AudioCue>? onPlayAudio,
  }) async {
    final currentTime = nowUtc ?? DateTime.utc(2026, 12, 15, 10);
    final initial = GameState.initial(
      nowUtc: DateTime.utc(2026, 12, 15, 10),
      rng: SeededRng(42),
    );
    final plant = PlantState(
      id: 'plant-1',
      strainId: 'amber_drift',
      phenotype: const {},
      stage: PlantStage.vegetative,
      ageSimSeconds: 86400,
      size: 0.2,
      moisture: 10,
      nutrients: 45,
      health: 90,
      stress: 20,
      potSizeLiters: 10,
      slotIndex: 0,
      careStats: const {},
    );
    final container = ProviderContainer(
      overrides: [
        gameSessionProvider.overrideWith(GameSession.new),
        clockProvider.overrideWithValue(FakeClock(currentTime)),
      ],
    );
    addTearDown(container.dispose);
    container.read(gameSessionProvider.notifier).currentState = initial
        .copyWith(
          player: initial.player.copyWith(jobId: jobId),
          unlocks: initial.unlocks.copyWith(
            categories: ['watering', 'nutrients', 'lighting', 'climate'],
          ),
          room: initial.room.copyWith(
            tent: 'grow_tent',
            equipment: EquipmentSetup(
              items: {
                'watering_can': EquipmentItemState(
                  id: 'watering_can',
                  type: 'watering_can',
                  tier: 'basic',
                ),
                'timer': EquipmentItemState(
                  id: 'timer',
                  type: 'timer',
                  tier: 'basic',
                  attributes: const {'onHour': 6, 'offHour': 0},
                ),
                'led_lamp': EquipmentItemState(
                  id: 'led_lamp',
                  type: 'led_lamp',
                  tier: 'basic',
                  attributes: const {'distanceCentimeters': 30},
                ),
                'exhaust_fan': EquipmentItemState(
                  id: 'exhaust_fan',
                  type: 'exhaust_fan',
                  tier: 'basic',
                  attributes: const {'speed': 1.0},
                ),
              },
            ),
          ),
          plants: [plant],
          inventory: [
            {'itemId': 'nutrient_set', 'quantity': 1},
          ],
        );

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          localizationsDelegates: const [
            ...GlobalMaterialLocalizations.delegates,
            AppLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('de'),
          home: GrowRoomScreen(
            currentJob: currentJob,
            utcOffsetFor: utcOffsetFor,
            onHapticFeedback: onHapticFeedback,
            onPlayAudio: onPlayAudio,
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    return container;
  }

  Future<void> openTentZone(WidgetTester tester, String zone) async {
    await tester.tap(find.byKey(const Key('tent-open')));
    // Advance past TentInteriorStage's 550ms walk-up animation.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 650));
    await tester.tap(find.byKey(Key('tent-zone-$zone')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
  }

  testWidgets('exposes local climate readings after opening the sensor panel', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pumpGrowRoom(tester);
    await openTentZone(tester, 'poleWall');

    expect(find.bySemanticsLabel(RegExp('Temperatur:')), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('Luftfeuchtigkeit:')), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('Luftaustausch:')), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('renders the landscape grow-room scene shell', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          localizationsDelegates: [
            ...GlobalMaterialLocalizations.delegates,
            AppLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          locale: Locale('de'),
          home: GrowRoomScreen(),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('DEIN GROW-RAUM'), findsOneWidget);
    expect(find.text('0 Pflanzen'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'keeps the tent stage and status panel visible on both viewports',
    (tester) async {
      for (final size in [const Size(960, 540), const Size(1000, 450)]) {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        await tester.pumpWidget(
          const ProviderScope(
            child: MaterialApp(
              localizationsDelegates: [
                ...GlobalMaterialLocalizations.delegates,
                AppLocalizations.delegate,
              ],
              supportedLocales: AppLocalizations.supportedLocales,
              locale: Locale('de'),
              home: GrowRoomScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('grow-room-tent-stage')), findsOneWidget);
        expect(find.byKey(const Key('grow-room-status-panel')), findsOneWidget);
        expect(
          tester
              .getSize(find.byKey(const Key('grow-room-status-panel')))
              .height,
          closeTo((size.height * 0.18).clamp(88.0, 176.0), 0.1),
        );
        final panelRect = tester.getRect(
          find.byKey(const Key('grow-room-status-panel')),
        );
        expect(panelRect.bottom, lessThanOrEqualTo(size.height));
        expect(panelRect.top, greaterThanOrEqualTo(size.height * 0.55));
        expect(tester.takeException(), isNull);
      }
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    },
  );

  testWidgets('shows plant metrics and waters through PlayerActions', (
    tester,
  ) async {
    var hapticCalls = 0;
    final container = await pumpGrowRoom(
      tester,
      onHapticFeedback: () => hapticCalls++,
    );
    await openTentZone(tester, 'floorPots');

    expect(find.text('Pflanzen & Pflanzplätze'), findsOneWidget);
    expect(find.text('Hängende Blätter'), findsOneWidget);
    final waterButton = find.byKey(const Key('grow-water-plant-1'));
    await tester.ensureVisible(waterButton);
    await tester.pump();
    expect(tester.widget<FilledButton>(waterButton).onPressed, isNotNull);
    await tester.tap(waterButton);
    await tester.pump(const Duration(milliseconds: 300));

    expect(
      container.read(gameSessionProvider)!.plants.single.moisture,
      greaterThan(10),
    );
    expect(hapticCalls, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'renders the interactive tent stage instead of the legacy Flame overlay',
    (tester) async {
      await pumpGrowRoom(tester);
      expect(find.byKey(const Key('tent-open')), findsOneWidget);
      expect(find.byType(GrowRoomScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('uses the S04 bedroom and tent cleanplate backgrounds', (
    tester,
  ) async {
    await pumpGrowRoom(tester);

    expect(
      find.byKey(const ValueKey<String>('s04-bedroom-bg')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey<String>('s04-tent-interior-bg')),
      findsNothing,
    );

    await tester.tap(find.byKey(const Key('tent-open')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 650));

    expect(
      find.byKey(const ValueKey<String>('s04-tent-interior-bg')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey<String>('s04-bedroom-bg')), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'locks care actions when a selected job has no shift definition',
    (tester) async {
      await pumpGrowRoom(tester, jobId: 'warehouse');
      await openTentZone(tester, 'floorPots');

      expect(
        find.text('Arbeitszeit-Prüfung derzeit nicht verfügbar'),
        findsOneWidget,
      );
      final waterButton = find.byKey(const Key('grow-water-plant-1'));
      await tester.ensureVisible(waterButton);
      await tester.pump();
      expect(tester.widget<FilledButton>(waterButton).onPressed, isNull);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('locks care actions during a configured job shift', (
    tester,
  ) async {
    final job = JobDef(
      id: 'warehouse',
      shiftStart: const Duration(hours: 9),
      shiftEnd: const Duration(hours: 17),
      payPerShift: 100,
    );
    await pumpGrowRoom(
      tester,
      jobId: 'warehouse',
      currentJob: job,
      utcOffsetFor: (_) => Duration.zero,
      nowUtc: DateTime.utc(2026, 12, 15, 10),
    );
    await openTentZone(tester, 'floorPots');

    expect(find.text('Während deiner Arbeitsschicht gesperrt'), findsOneWidget);
    final waterButton = find.byKey(const Key('grow-water-plant-1'));
    await tester.ensureVisible(waterButton);
    await tester.pump();
    expect(tester.widget<FilledButton>(waterButton).onPressed, isNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets('applies injected utcOffsetFor when evaluating work shifts', (
    tester,
  ) async {
    final job = JobDef(
      id: 'warehouse',
      shiftStart: const Duration(hours: 9),
      shiftEnd: const Duration(hours: 17),
      payPerShift: 100,
    );
    await pumpGrowRoom(
      tester,
      jobId: 'warehouse',
      currentJob: job,
      utcOffsetFor: (_) => const Duration(hours: 2),
      nowUtc: DateTime.utc(2026, 12, 15, 8),
    );

    expect(find.text('Während deiner Arbeitsschicht gesperrt'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('unlocks care actions after the configured shift ends', (
    tester,
  ) async {
    final job = JobDef(
      id: 'warehouse',
      shiftStart: const Duration(hours: 9),
      shiftEnd: const Duration(hours: 17),
      payPerShift: 100,
    );
    await pumpGrowRoom(
      tester,
      jobId: 'warehouse',
      currentJob: job,
      utcOffsetFor: (_) => Duration.zero,
      nowUtc: DateTime.utc(2026, 12, 15, 18),
    );
    await openTentZone(tester, 'floorPots');

    final waterButton = find.byKey(const Key('grow-water-plant-1'));
    await tester.ensureVisible(waterButton);
    await tester.pump();
    expect(tester.widget<FilledButton>(waterButton).onPressed, isNotNull);
    expect(find.text('Während deiner Arbeitsschicht gesperrt'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('exposes timer, lamp and fan controls', (tester) async {
    await pumpGrowRoom(tester);
    await openTentZone(tester, 'lamp');
    await tester.scrollUntilVisible(
      find.byKey(const Key('grow-save-light-schedule')),
      300,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.pump();

    expect(find.byKey(const Key('grow-save-light-schedule')), findsOneWidget);
    expect(find.byKey(const Key('grow-save-lamp-height')), findsOneWidget);
    expect(find.byKey(const Key('grow-save-fan-exhaust_fan')), findsOneWidget);
    expect(find.text('Grow-Tagebuch'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  testWidgets('health and stress use accessible labels at 1.3x scale', (
    tester,
  ) async {
    tester.binding.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(
      tester.binding.platformDispatcher.clearTextScaleFactorTestValue,
    );
    tester.view.physicalSize = const Size(1920, 1080);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final semantics = tester.ensureSemantics();
    await pumpGrowRoom(tester);
    await openTentZone(tester, 'floorPots');
    expect(find.bySemanticsLabel('Gesundheit: 90 %'), findsOneWidget);
    expect(find.bySemanticsLabel('Stress: 20 %'), findsOneWidget);
    expect(tester.takeException(), isNull);
    semantics.dispose();
  });

  testWidgets('plants a seed from inventory into an empty grow slot', (
    tester,
  ) async {
    final nowUtc = DateTime.utc(2026, 12, 16, 10);
    final initial = GameState.initial(nowUtc: nowUtc, rng: SeededRng(99));
    final container = ProviderContainer(
      overrides: [
        gameSessionProvider.overrideWith(GameSession.new),
        clockProvider.overrideWithValue(FakeClock(nowUtc)),
      ],
    );
    addTearDown(container.dispose);
    container.read(gameSessionProvider.notifier).currentState = initial
        .copyWith(
          unlocks: initial.unlocks.copyWith(
            categories: ['genetics', 'seedshop_feminized', 'soil_pots_entry'],
          ),
          room: initial.room.copyWith(
            tent: 'tent_t1_01',
            equipment: EquipmentSetup(
              items: {
                'soil_t1_03': EquipmentItemState(
                  id: 'soil_t1_03',
                  type: 'fabric_pot',
                  tier: '1',
                ),
              },
            ),
          ),
          inventory: [
            {'itemId': 'seed_t1_01', 'quantity': 1, 'remainingUnits': 3},
            {'itemId': 'soil_t1_01', 'quantity': 1, 'remainingUnits': 20},
          ],
        );

    final cues = <AudioCue>[];
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          localizationsDelegates: const [
            ...GlobalMaterialLocalizations.delegates,
            AppLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('de'),
          home: GrowRoomScreen(onPlayAudio: cues.add),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await openTentZone(tester, 'floorPots');

    final plantButton = find.byKey(const Key('grow-room-plant-slot-0'));
    await tester.ensureVisible(plantButton);
    await tester.pump();
    await tester.tap(plantButton);

    final option = find.byKey(const Key('plant-seed-option-seed_t1_01'));
    final emptyNotice = find.byKey(const Key('plant-seed-empty-notice'));
    // The dialog loads and parses two rootBundle assets before it is shown.
    // Wait for either terminal dialog state instead of assuming 50 ms is enough.
    for (
      var attempt = 0;
      attempt < 80 &&
          option.evaluate().isEmpty &&
          emptyNotice.evaluate().isEmpty;
      attempt++
    ) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 25)),
      );
      await tester.pump();
    }
    await tester.pump(const Duration(milliseconds: 300));

    expect(emptyNotice, findsNothing);
    expect(option, findsOneWidget);
    await tester.tap(
      find.descendant(of: option, matching: find.byType(FilledButton)),
    );
    await tester.pump(const Duration(milliseconds: 300));

    final updated = container.read(gameSessionProvider)!;
    expect(updated.plants, hasLength(1));
    expect(updated.plants.single.slotIndex, 0);
    expect(cues, contains(AudioCue.plantSeed));
    expect(tester.takeException(), isNull);
  });

  testWidgets('removes a dead plant when shears are equipped', (tester) async {
    final nowUtc = DateTime.utc(2026, 12, 16, 10);
    final initial = GameState.initial(nowUtc: nowUtc, rng: SeededRng(101));
    final deadPlant = PlantState(
      id: 'plant-dead',
      strainId: 'amber_drift',
      phenotype: const {},
      stage: PlantStage.vegetative,
      ageSimSeconds: 86400,
      size: 0.2,
      moisture: 0,
      nutrients: 20,
      health: 0,
      stress: 100,
      potSizeLiters: 11,
      slotIndex: 0,
      careStats: const {},
    );
    final container = ProviderContainer(
      overrides: [
        gameSessionProvider.overrideWith(GameSession.new),
        clockProvider.overrideWithValue(FakeClock(nowUtc)),
      ],
    );
    addTearDown(container.dispose);
    container.read(gameSessionProvider.notifier).currentState = initial
        .copyWith(
          unlocks: initial.unlocks.copyWith(categories: ['genetics']),
          room: initial.room.copyWith(
            tent: 'tent_t1_01',
            equipment: EquipmentSetup(
              items: {
                'shears': EquipmentItemState(
                  id: 'shears',
                  type: 'shears',
                  tier: '1',
                ),
              },
            ),
          ),
          plants: [deadPlant],
        );

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          localizationsDelegates: [
            ...GlobalMaterialLocalizations.delegates,
            AppLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          locale: Locale('de'),
          home: GrowRoomScreen(),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await openTentZone(tester, 'floorPots');

    final removeBtn = find.byKey(const Key('grow-room-remove-dead-plant-dead'));
    await tester.ensureVisible(removeBtn);
    await tester.pump();
    await tester.tap(removeBtn);
    await tester.pump(const Duration(milliseconds: 300));

    expect(container.read(gameSessionProvider)!.plants, isEmpty);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'refreshes visible tent equipment when the saved game state changes',
    (tester) async {
      final container = await pumpGrowRoom(tester);
      await openTentZone(tester, 'lamp');
      expect(find.byKey(const Key('tent-asset-slot-led_t1_01')), findsNothing);

      final current = container.read(gameSessionProvider)!;
      container.read(gameSessionProvider.notifier).currentState = current
          .copyWith(
            room: current.room.copyWith(
              equipment: EquipmentSetup(
                items: {
                  ...current.room.equipment.items,
                  'lamp': EquipmentItemState(
                    id: 'lamp',
                    type: 'led_lamp',
                    tier: 'tier_1',
                    attributes: const {'sourceProductId': 'led_t1_01'},
                  ),
                },
              ),
            ),
          );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(
        find.byKey(const Key('tent-asset-slot-led_t1_01')),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('emits tentZip, waterSplash and fanSwitch audio cues', (
    tester,
  ) async {
    final cues = <AudioCue>[];
    await pumpGrowRoom(tester, onPlayAudio: cues.add);

    expect(cues, isNot(contains(AudioCue.tentZipOpen)));
    expect(cues, isNot(contains(AudioCue.tentZipClose)));
    await openTentZone(tester, 'floorPots');
    expect(cues, contains(AudioCue.tentZipOpen));

    final waterBtn = find.byKey(const Key('grow-water-plant-1'));
    await tester.ensureVisible(waterBtn);
    await tester.pump();
    await tester.tap(waterBtn);
    await tester.pump(const Duration(milliseconds: 300));
    expect(cues, contains(AudioCue.waterSplash));

    // Close the plant-zone dialog first; the tent zipper is behind it.
    await tester.tap(find.text('Schließen'));
    await tester.pump(const Duration(milliseconds: 300));
    final closeTent = find.byKey(const Key('tent-close'));
    await tester.tap(closeTent);
    await tester.pump(const Duration(milliseconds: 300));
    expect(cues, contains(AudioCue.tentZipClose));
    // The lamp zone is only available after reopening the tent.
    await tester.tap(find.byKey(const Key('tent-open')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 650));
    await tester.tap(find.byKey(const Key('tent-zone-lamp')));
    await tester.pump(const Duration(milliseconds: 300));
    final fanBtn = find.byKey(const Key('grow-save-fan-exhaust_fan'));
    await tester.ensureVisible(fanBtn);
    await tester.pump();
    await tester.tap(fanBtn);
    await tester.pump(const Duration(milliseconds: 300));
    expect(cues, contains(AudioCue.fanSwitch));
    expect(tester.takeException(), isNull);
  });
}

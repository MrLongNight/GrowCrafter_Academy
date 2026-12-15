import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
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
  testWidgets('exposes climate readings as complete screen-reader labels', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    addTearDown(semantics.dispose);
    await pumpGrowRoom(tester);

    expect(
      find.bySemanticsLabel(RegExp(r'^Temperatur: .+ °C  Future<ProviderContainer> pumpGrowRoom(
    WidgetTester tester, {
    String? jobId,
    JobDef? currentJob,
    DateTime? nowUtc,
    VoidCallback? onHapticFeedback,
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
          localizationsDelegates: [
            ...GlobalMaterialLocalizations.delegates,
            AppLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          locale: Locale('de'),
          home: GrowRoomScreen(
            currentJob: currentJob,
            onHapticFeedback: onHapticFeedback,
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    return container;
  }

  testWidgets('renders the landscape grow-room scene shell', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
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

  testWidgets('shows plant metrics and waters through PlayerActions', (
    tester,
  ) async {
    var hapticCalls = 0;
    final container = await pumpGrowRoom(
      tester,
      onHapticFeedback: () => hapticCalls++,
    );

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
    'locks care actions when a selected job has no shift definition',
    (tester) async {
      await pumpGrowRoom(tester, jobId: 'warehouse');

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
      nowUtc: DateTime.utc(2026, 12, 15, 10),
    );

    expect(find.text('Während deiner Arbeitsschicht gesperrt'), findsOneWidget);
    final waterButton = find.byKey(const Key('grow-water-plant-1'));
    await tester.ensureVisible(waterButton);
    await tester.pump();
    expect(tester.widget<FilledButton>(waterButton).onPressed, isNull);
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
      nowUtc: DateTime.utc(2026, 12, 15, 18),
    );

    final waterButton = find.byKey(const Key('grow-water-plant-1'));
    await tester.ensureVisible(waterButton);
    await tester.pump();
    expect(tester.widget<FilledButton>(waterButton).onPressed, isNotNull);
    expect(find.text('Während deiner Arbeitsschicht gesperrt'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('exposes timer, lamp and fan controls', (tester) async {
    await pumpGrowRoom(tester);
    await tester.scrollUntilVisible(
      find.byKey(const Key('grow-save-light-schedule')),
      300,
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
    expect(find.bySemanticsLabel('Gesundheit: 90 %'), findsOneWidget);
    expect(find.bySemanticsLabel('Stress: 20 %'), findsOneWidget);
    expect(tester.takeException(), isNull);
    semantics.dispose();
  });
}
)),
      findsOneWidget,
    );
    expect(
      find.bySemanticsLabel(RegExp(r'^Luftfeuchtigkeit: .+ %  Future<ProviderContainer> pumpGrowRoom(
    WidgetTester tester, {
    String? jobId,
    JobDef? currentJob,
    DateTime? nowUtc,
    VoidCallback? onHapticFeedback,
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
          localizationsDelegates: [
            ...GlobalMaterialLocalizations.delegates,
            AppLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          locale: Locale('de'),
          home: GrowRoomScreen(
            currentJob: currentJob,
            onHapticFeedback: onHapticFeedback,
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    return container;
  }

  testWidgets('renders the landscape grow-room scene shell', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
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

  testWidgets('shows plant metrics and waters through PlayerActions', (
    tester,
  ) async {
    var hapticCalls = 0;
    final container = await pumpGrowRoom(
      tester,
      onHapticFeedback: () => hapticCalls++,
    );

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
    'locks care actions when a selected job has no shift definition',
    (tester) async {
      await pumpGrowRoom(tester, jobId: 'warehouse');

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
      nowUtc: DateTime.utc(2026, 12, 15, 10),
    );

    expect(find.text('Während deiner Arbeitsschicht gesperrt'), findsOneWidget);
    final waterButton = find.byKey(const Key('grow-water-plant-1'));
    await tester.ensureVisible(waterButton);
    await tester.pump();
    expect(tester.widget<FilledButton>(waterButton).onPressed, isNull);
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
      nowUtc: DateTime.utc(2026, 12, 15, 18),
    );

    final waterButton = find.byKey(const Key('grow-water-plant-1'));
    await tester.ensureVisible(waterButton);
    await tester.pump();
    expect(tester.widget<FilledButton>(waterButton).onPressed, isNotNull);
    expect(find.text('Während deiner Arbeitsschicht gesperrt'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('exposes timer, lamp and fan controls', (tester) async {
    await pumpGrowRoom(tester);
    await tester.scrollUntilVisible(
      find.byKey(const Key('grow-save-light-schedule')),
      300,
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
    expect(find.bySemanticsLabel('Gesundheit: 90 %'), findsOneWidget);
    expect(find.bySemanticsLabel('Stress: 20 %'), findsOneWidget);
    expect(tester.takeException(), isNull);
    semantics.dispose();
  });
}
)),
      findsOneWidget,
    );
    expect(
      find.bySemanticsLabel(RegExp(r'^Luftaustausch: .+ %  Future<ProviderContainer> pumpGrowRoom(
    WidgetTester tester, {
    String? jobId,
    JobDef? currentJob,
    DateTime? nowUtc,
    VoidCallback? onHapticFeedback,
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
          localizationsDelegates: [
            ...GlobalMaterialLocalizations.delegates,
            AppLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          locale: Locale('de'),
          home: GrowRoomScreen(
            currentJob: currentJob,
            onHapticFeedback: onHapticFeedback,
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    return container;
  }

  testWidgets('renders the landscape grow-room scene shell', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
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

  testWidgets('shows plant metrics and waters through PlayerActions', (
    tester,
  ) async {
    var hapticCalls = 0;
    final container = await pumpGrowRoom(
      tester,
      onHapticFeedback: () => hapticCalls++,
    );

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
    'locks care actions when a selected job has no shift definition',
    (tester) async {
      await pumpGrowRoom(tester, jobId: 'warehouse');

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
      nowUtc: DateTime.utc(2026, 12, 15, 10),
    );

    expect(find.text('Während deiner Arbeitsschicht gesperrt'), findsOneWidget);
    final waterButton = find.byKey(const Key('grow-water-plant-1'));
    await tester.ensureVisible(waterButton);
    await tester.pump();
    expect(tester.widget<FilledButton>(waterButton).onPressed, isNull);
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
      nowUtc: DateTime.utc(2026, 12, 15, 18),
    );

    final waterButton = find.byKey(const Key('grow-water-plant-1'));
    await tester.ensureVisible(waterButton);
    await tester.pump();
    expect(tester.widget<FilledButton>(waterButton).onPressed, isNotNull);
    expect(find.text('Während deiner Arbeitsschicht gesperrt'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('exposes timer, lamp and fan controls', (tester) async {
    await pumpGrowRoom(tester);
    await tester.scrollUntilVisible(
      find.byKey(const Key('grow-save-light-schedule')),
      300,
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
    expect(find.bySemanticsLabel('Gesundheit: 90 %'), findsOneWidget);
    expect(find.bySemanticsLabel('Stress: 20 %'), findsOneWidget);
    expect(tester.takeException(), isNull);
    semantics.dispose();
  });
}
)),
      findsOneWidget,
    );
  });

  Future<ProviderContainer> pumpGrowRoom(
    WidgetTester tester, {
    String? jobId,
    JobDef? currentJob,
    DateTime? nowUtc,
    VoidCallback? onHapticFeedback,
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
          localizationsDelegates: [
            ...GlobalMaterialLocalizations.delegates,
            AppLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          locale: Locale('de'),
          home: GrowRoomScreen(
            currentJob: currentJob,
            onHapticFeedback: onHapticFeedback,
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    return container;
  }

  testWidgets('renders the landscape grow-room scene shell', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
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

  testWidgets('shows plant metrics and waters through PlayerActions', (
    tester,
  ) async {
    var hapticCalls = 0;
    final container = await pumpGrowRoom(
      tester,
      onHapticFeedback: () => hapticCalls++,
    );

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
    'locks care actions when a selected job has no shift definition',
    (tester) async {
      await pumpGrowRoom(tester, jobId: 'warehouse');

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
      nowUtc: DateTime.utc(2026, 12, 15, 10),
    );

    expect(find.text('Während deiner Arbeitsschicht gesperrt'), findsOneWidget);
    final waterButton = find.byKey(const Key('grow-water-plant-1'));
    await tester.ensureVisible(waterButton);
    await tester.pump();
    expect(tester.widget<FilledButton>(waterButton).onPressed, isNull);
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
      nowUtc: DateTime.utc(2026, 12, 15, 18),
    );

    final waterButton = find.byKey(const Key('grow-water-plant-1'));
    await tester.ensureVisible(waterButton);
    await tester.pump();
    expect(tester.widget<FilledButton>(waterButton).onPressed, isNotNull);
    expect(find.text('Während deiner Arbeitsschicht gesperrt'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('exposes timer, lamp and fan controls', (tester) async {
    await pumpGrowRoom(tester);
    await tester.scrollUntilVisible(
      find.byKey(const Key('grow-save-light-schedule')),
      300,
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
    expect(find.bySemanticsLabel('Gesundheit: 90 %'), findsOneWidget);
    expect(find.bySemanticsLabel('Stress: 20 %'), findsOneWidget);
    expect(tester.takeException(), isNull);
    semantics.dispose();
  });
}

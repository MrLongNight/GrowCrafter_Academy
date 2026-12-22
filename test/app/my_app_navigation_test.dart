import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/app/game_session.dart';
import 'package:growcrafter_academy/core/random/seeded_rng.dart';
import 'package:growcrafter_academy/core/state/game_state.dart';
import 'package:growcrafter_academy/core/time/clock.dart';
import 'package:growcrafter_academy/core/time/time_controller.dart';
import 'package:growcrafter_academy/main.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('city destination plays a short street transition first', (
    tester,
  ) async {
    tester.binding.platformDispatcher.localesTestValue = const [Locale('de')];
    addTearDown(tester.binding.platformDispatcher.clearLocalesTestValue);
    final container = ProviderContainer();
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MyApp(enableLifecycle: false, enableIntro: false),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(
      find.byKey(const Key('city-map-destination-s03Wohnzimmer')),
    );
    await tester.pump();
    expect(find.byKey(const Key('scene-transition-screen')), findsOneWidget);
    expect(
      find.byKey(const Key('world-stage-S05_stadtstrasse_01')),
      findsOneWidget,
    );
    expect(find.byKey(const Key('scene-transition-walker')), findsOneWidget);
    expect(find.byKey(const Key('world-hud-map')), findsNothing);
    expect(find.byKey(const Key('world-hud-inventory')), findsNothing);

    await tester.pump(const Duration(milliseconds: 1300));
    await tester.pump();
    expect(find.byKey(const Key('scene-transition-screen')), findsNothing);
    expect(find.byKey(const Key('world-stage-S03_wohnzimmer')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('city map is the hub and settings return to it', (tester) async {
    tester.binding.platformDispatcher.localesTestValue = const [Locale('de')];
    addTearDown(tester.binding.platformDispatcher.clearLocalesTestValue);

    final container = ProviderContainer();
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MyApp(enableLifecycle: false, enableIntro: false),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('city-map-artwork')), findsOneWidget);
    expect(
      find.byKey(const Key('city-map-destination-s05Stadtstrasse01')),
      findsNothing,
    );
    expect(
      find.byKey(const Key('city-map-destination-s06Stadtstrasse02')),
      findsNothing,
    );
    await tester.tap(
      find.byKey(const Key('city-map-destination-s03Wohnzimmer')),
    );
    // The world stage has looping sprites; advance the finite transition only.
    await tester.pump(const Duration(milliseconds: 1300));
    await tester.pump();
    expect(find.byKey(const Key('world-stage-S03_wohnzimmer')), findsOneWidget);

    await tester.tap(find.byKey(const Key('world-hud-settings')));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Einstellungen'), findsOneWidget);

    await tester.tap(find.byKey(const Key('settings-time-factor')));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.text('2×').last);
    await tester.pump(const Duration(milliseconds: 400));
    expect(
      container.read(gameSessionProvider)?.time.permanentFactor,
      SpeedFactor.x2,
    );

    await tester.binding.handlePopRoute();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byKey(const Key('world-stage-S03_wohnzimmer')), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byKey(const Key('city-map-artwork')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('game-first root opens the 16:9 world instead of dashboard', (
    tester,
  ) async {
    tester.binding.platformDispatcher.localesTestValue = const [Locale('de')];
    addTearDown(tester.binding.platformDispatcher.clearLocalesTestValue);
    final container = ProviderContainer();
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MyApp(
          enableLifecycle: false,
          showMainMenu: false,
          enableIntro: false,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('city-map-artwork')), findsOneWidget);
    expect(find.byKey(const Key('home-content-constraints')), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('world HUD opens backpack inventory and GrowLink directly', (
    tester,
  ) async {
    tester.binding.platformDispatcher.localesTestValue = const [Locale('de')];
    addTearDown(tester.binding.platformDispatcher.clearLocalesTestValue);

    final container = ProviderContainer();
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MyApp(enableLifecycle: false, enableIntro: false),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('city-map-inventory')));
    // Shop UI contains ongoing animations; wait for route rendering without
    // requiring the entire widget tree to become idle.
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump();
    expect(find.byKey(const Key('dmi-shop-inventory-tab')), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump();
    expect(find.byKey(const Key('city-map-artwork')), findsOneWidget);

    await tester.tap(find.byKey(const Key('city-map-growlink')));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump();
    expect(find.byKey(const Key('growlink-no-sensor')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('world map opens as a dedicated route and returns home', (
    tester,
  ) async {
    tester.binding.platformDispatcher.localesTestValue = const [Locale('de')];
    addTearDown(tester.binding.platformDispatcher.clearLocalesTestValue);

    final container = ProviderContainer();
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MyApp(enableLifecycle: false, enableIntro: false),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const Key('city-map-destination-s03Wohnzimmer')),
    );
    await tester.pump(const Duration(milliseconds: 1300));
    await tester.pump();
    await tester.tap(find.byKey(const Key('world-hud-map')));
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byKey(const Key('city-map-artwork')), findsOneWidget);
    expect(
      find.byKey(const Key('city-map-destination-s03Wohnzimmer')),
      findsOneWidget,
    );

    await tester.tap(
      find.byKey(const Key('city-map-destination-s03Wohnzimmer')),
    );
    await tester.pump(const Duration(milliseconds: 1300));
    await tester.pump();

    expect(find.byKey(const Key('city-map-artwork')), findsNothing);
    expect(find.byKey(const Key('world-stage-S03_wohnzimmer')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('persists selected language in GameState.settings.language', (
    tester,
  ) async {
    tester.binding.platformDispatcher.localesTestValue = const [Locale('de')];
    addTearDown(tester.binding.platformDispatcher.clearLocalesTestValue);

    final container = ProviderContainer();
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MyApp(enableLifecycle: false, enableIntro: false),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('city-map-settings')));
    await tester.pumpAndSettle();

    expect(container.read(gameSessionProvider)?.settings.language, 'de');

    await tester.tap(find.text('Englisch'));
    await tester.pumpAndSettle();
    expect(container.read(gameSessionProvider)?.settings.language, 'en');

    await tester.tap(find.text('System default'));
    await tester.pumpAndSettle();
    expect(container.read(gameSessionProvider)?.settings.language, 'de');
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'wires default warehouse job and UTC offset from MyApp to GrowRoomScreen',
    (tester) async {
      tester.binding.platformDispatcher.localesTestValue = const [Locale('de')];
      addTearDown(tester.binding.platformDispatcher.clearLocalesTestValue);

      final shiftTimeUtc = DateTime.utc(2026, 12, 15, 10);
      final container = ProviderContainer(
        overrides: [clockProvider.overrideWithValue(FakeClock(shiftTimeUtc))],
      );
      addTearDown(container.dispose);
      final initial = GameState.initial(
        nowUtc: shiftTimeUtc,
        rng: SeededRng(5),
      );
      container.read(gameSessionProvider.notifier).currentState = initial
          .copyWith(player: initial.player.copyWith(jobId: 'warehouse'));

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MyApp(
            enableLifecycle: false,
            enableIntro: false,
            utcOffsetFor: (_) => Duration.zero,
          ),
        ),
      );
      await tester.pumpAndSettle();

      final growRoomButton = find.byKey(const Key('city-map-work'));
      await tester.ensureVisible(growRoomButton);
      await tester.pumpAndSettle();
      await tester.tap(growRoomButton);
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      expect(
        find.text('Während deiner Arbeitsschicht gesperrt'),
        findsOneWidget,
      );
      expect(
        find.text('Arbeitszeit-Prüfung derzeit nicht verfügbar'),
        findsNothing,
      );
      expect(tester.takeException(), isNull);
    },
  );
}

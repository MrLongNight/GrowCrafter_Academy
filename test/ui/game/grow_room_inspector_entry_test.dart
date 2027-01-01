import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/app/game_session.dart';
import 'package:growcrafter_academy/core/random/seeded_rng.dart';
import 'package:growcrafter_academy/core/sim/plant_state.dart';
import 'package:growcrafter_academy/core/state/game_state.dart';
import 'package:growcrafter_academy/l10n/generated/app_localizations.dart';
import 'package:growcrafter_academy/ui/game/grow_room_screen.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('opens and closes the 3D plant inspector from the plant panel', (
    tester,
  ) async {
    final initial = GameState.initial(
      nowUtc: DateTime.utc(2026, 12, 15, 10),
      rng: SeededRng(42),
    );
    final plant = PlantState(
      id: 'plant-inspector-test',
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
      overrides: [gameSessionProvider.overrideWith(GameSession.new)],
    );
    addTearDown(container.dispose);
    container.read(gameSessionProvider.notifier).currentState = initial
        .copyWith(plants: [plant]);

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
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('tent-open')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 650));
    await tester.tap(find.byKey(const Key('tent-zone-floorPots')));
    await tester.pumpAndSettle();

    final openInspector = find.byKey(const Key('grow-open-plant-3d-inspector'));
    expect(openInspector, findsOneWidget);
    await tester.ensureVisible(openInspector);
    await tester.pumpAndSettle();
    await tester.tap(openInspector);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('plant-3d-inspector-dialog')), findsOneWidget);
    await tester.tap(find.byIcon(Icons.close).last);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('plant-3d-inspector-dialog')), findsNothing);
    expect(tester.takeException(), isNull);
  });
}

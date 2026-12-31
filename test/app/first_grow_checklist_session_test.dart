import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/app/game_session.dart';
import 'package:growcrafter_academy/core/events/game_event.dart';
import 'package:growcrafter_academy/core/random/seeded_rng.dart';
import 'package:growcrafter_academy/core/state/game_state.dart';

void main() {
  test('applies every first-grow event to session progress idempotently', () {
    final container = ProviderContainer(
      overrides: [gameSessionProvider.overrideWith(GameSession.new)],
    );
    addTearDown(container.dispose);

    final initial = GameState.initial(
      nowUtc: DateTime.utc(2026, 1, 1),
      rng: SeededRng(7),
    );
    final session = container.read(gameSessionProvider.notifier)
      ..currentState = initial.copyWith(
        progress: {
          ...initial.progress,
          'firstGrowChecklist': {
            'completed': [false, false, false, false, false],
            'dismissed': false,
          },
        },
      );

    const events = <GameEvent>[
      EquipmentPurchased(),
      GrowTentOpened(),
      SeedPlanted(),
      PlantCarePerformed(),
      CourseCompleted(),
    ];
    session.pendingEvents = events;

    final checklist =
        session.currentState!.progress['firstGrowChecklist']!
            as Map<String, Object?>;
    expect(checklist['completed'], [true, true, true, true, true]);
    expect(checklist['dismissed'], false);

    final afterFirstApplication = session.currentState;
    session.pendingEvents = events;
    expect(identical(session.currentState, afterFirstApplication), isTrue);
  });

  test('keeps manual checkmarks and other checklist metadata intact', () {
    final container = ProviderContainer(
      overrides: [gameSessionProvider.overrideWith(GameSession.new)],
    );
    addTearDown(container.dispose);

    final initial = GameState.initial(
      nowUtc: DateTime.utc(2026, 1, 1),
      rng: SeededRng(8),
    );
    final session = container.read(gameSessionProvider.notifier)
      ..currentState = initial.copyWith(
        progress: {
          ...initial.progress,
          'firstGrowChecklist': {
            'completed': [false, true, false, false, false],
            'dismissed': true,
            'source': 'manual',
          },
        },
      );

    session.pendingEvents = const [
      EquipmentPurchased(),
      SeedPlanted(),
      PlantCarePerformed(),
      CourseCompleted(),
    ];

    final checklist =
        session.currentState!.progress['firstGrowChecklist']!
            as Map<String, Object?>;
    expect(checklist['completed'], [true, true, true, true, true]);
    expect(checklist['dismissed'], true);
    expect(checklist['source'], 'manual');
  });

  test('grow-mode unlock also completes the open-tent step', () {
    final container = ProviderContainer(
      overrides: [gameSessionProvider.overrideWith(GameSession.new)],
    );
    addTearDown(container.dispose);

    final initial = GameState.initial(
      nowUtc: DateTime.utc(2026, 1, 1),
      rng: SeededRng(9),
    );
    final session = container.read(gameSessionProvider.notifier)
      ..currentState = initial.copyWith(
        progress: {
          ...initial.progress,
          'firstGrowChecklist': {
            'completed': [false, false, false, false, false],
            'dismissed': false,
          },
        },
      );

    session.pendingEvents = const [GrowModeUnlocked()];
    final checklist =
        session.currentState!.progress['firstGrowChecklist']!
            as Map<String, Object?>;
    expect(checklist['completed'], [false, true, false, false, false]);
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/core/events/first_grow_checklist_reducer.dart';
import 'package:growcrafter_academy/core/events/game_event.dart';

void main() {
  test('identifies checklist and non-checklist domain events', () {
    expect(isFirstGrowChecklistEvent(const EquipmentPurchased()), isTrue);
    expect(isFirstGrowChecklistEvent(const GrowModeUnlocked()), isTrue);
    expect(isFirstGrowChecklistEvent(const GrowTentOpened()), isTrue);
    expect(isFirstGrowChecklistEvent(const SeedPlanted()), isTrue);
    expect(isFirstGrowChecklistEvent(const PlantCarePerformed()), isTrue);
    expect(isFirstGrowChecklistEvent(const CourseCompleted()), isTrue);
    expect(isFirstGrowChecklistEvent(const BoostExpired()), isFalse);
    expect(isFirstGrowChecklistEvent(const SaveFailed()), isFalse);
  });

  test('maps each GAME-03 event to its canonical checklist step', () {
    var steps = const [false, false, false, false, false];

    steps = applyFirstGrowEvent(steps, const EquipmentPurchased());
    expect(steps, [true, false, false, false, false]);

    steps = applyFirstGrowEvent(steps, const GrowModeUnlocked());
    expect(steps, [true, true, false, false, false]);

    steps = applyFirstGrowEvent(steps, const SeedPlanted());
    expect(steps, [true, true, true, false, false]);

    steps = applyFirstGrowEvent(steps, const PlantCarePerformed());
    expect(steps, [true, true, true, true, false]);

    steps = applyFirstGrowEvent(steps, const CourseCompleted());
    expect(steps, [true, true, true, true, true]);
  });

  test('maps GrowTentOpened to the open-grow-tent step', () {
    final steps = applyFirstGrowEvent(const [
      true,
      false,
      false,
      false,
      false,
    ], const GrowTentOpened());
    expect(steps, [true, true, false, false, false]);
  });

  test('preserves manual checkmarks and ignores unrelated events', () {
    final next = applyFirstGrowEvent(const [
      false,
      true,
      false,
      false,
      false,
    ], const BoostExpired());
    expect(next, [false, true, false, false, false]);

    final normalized = applyFirstGrowEvent(const [
      true,
    ], const PlantCarePerformed());
    expect(normalized, [true, false, false, true, false]);
  });
}

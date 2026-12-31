import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/core/events/first_grow_checklist_reducer.dart';
import 'package:growcrafter_academy/core/events/game_event.dart';

void main() {
  test('maps each GAME-03 event to its canonical checklist step', () {
    var steps = const [false, false, false, false, false];

    steps = applyFirstGrowEvent(steps, const EquipmentPurchased());
    expect(steps, [true, false, false, false, false]);

    steps = applyFirstGrowEvent(steps, const SeedPlanted());
    expect(steps, [true, false, true, false, false]);

    steps = applyFirstGrowEvent(steps, const PlantCarePerformed());
    expect(steps, [true, false, true, true, false]);

    steps = applyFirstGrowEvent(steps, const CourseCompleted());
    expect(steps, [true, false, true, true, true]);
  });

  test('preserves manual checkmarks and ignores unrelated events', () {
    final next = applyFirstGrowEvent(const [
      false,
      true,
      false,
      false,
      false,
    ], const GrowModeUnlocked());
    expect(next, [false, true, false, false, false]);

    final normalized = applyFirstGrowEvent(const [
      true,
    ], const PlantCarePerformed());
    expect(normalized, [true, false, false, true, false]);
  });
}

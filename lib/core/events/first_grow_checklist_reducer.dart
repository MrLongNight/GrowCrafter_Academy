import 'package:growcrafter_academy/core/events/game_event.dart';

/// Canonical order of the five guided-first-grow checklist steps.
enum FirstGrowStepId {
  /// Step 0: Buy starter equipment or seeds.
  buyStarterItems,

  /// Step 1: Open the grow tent.
  openGrowTent,

  /// Step 2: Plant the first seed.
  startPlant,

  /// Step 3: Perform the first care action.
  performFirstCare,

  /// Step 4: Complete an Academy course part.
  completeCourse,
}

/// Whether [event] advances one of the guided-first-grow checklist steps.
bool isFirstGrowChecklistEvent(GameEvent event) =>
    event is EquipmentPurchased ||
    event is GrowModeUnlocked ||
    event is GrowTentOpened ||
    event is SeedPlanted ||
    event is PlantCarePerformed ||
    event is CourseCompleted;

/// Applies a domain [event] to the persisted 5-step checklist flags.
///
/// Existing `true` flags are never cleared so manual toggles stay intact.
List<bool> applyFirstGrowEvent(List<bool> current, GameEvent event) {
  final next = List<bool>.generate(
    FirstGrowStepId.values.length,
    (index) => index < current.length && current[index],
  );
  switch (event) {
    case EquipmentPurchased():
      next[FirstGrowStepId.buyStarterItems.index] = true;
    case GrowModeUnlocked():
      next[FirstGrowStepId.openGrowTent.index] = true;
    case GrowTentOpened():
      next[FirstGrowStepId.openGrowTent.index] = true;
    case SeedPlanted():
      next[FirstGrowStepId.startPlant.index] = true;
    case PlantCarePerformed():
      next[FirstGrowStepId.performFirstCare.index] = true;
    case CourseCompleted():
      next[FirstGrowStepId.completeCourse.index] = true;
    case PlantStageChanged() ||
        PlantDied() ||
        HarvestReady() ||
        SaveRecovered() ||
        OfflineSummary() ||
        SurplusDisposed() ||
        SaveRestoreWarning() ||
        BoostExpired() ||
        ClockMovedBackwards() ||
        CatchUpCapped() ||
        SaveFailed():
      break;
  }
  return List<bool>.unmodifiable(next);
}

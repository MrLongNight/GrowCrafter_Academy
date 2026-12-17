import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/core/sim/harvest/harvest_calculator.dart';
import 'package:growcrafter_academy/core/sim/harvest/harvest_process.dart';

void main() {
  HarvestResult result() => const HarvestResult(
    wetWeightGrams: 200,
    dryWeightGrams: 44,
    qualityFactor: 0.8,
    lightEnergyFactor: 1,
    careYieldFactor: 1,
    stressFactor: 1,
    potSizeFactor: 1,
    plantDensityFactor: 1,
    ripenessYieldFactor: 1,
  );

  HarvestProcess process() => HarvestProcess.start(
    id: 'harvest-1',
    plantId: 'plant-1',
    strainId: 'amber_drift',
    harvestedAtUtc: DateTime.utc(2026, 12, 15),
    harvest: result(),
  );

  group('HarvestProcess', () {
    test('moves from drying through curing into storage', () {
      final dried = process().advanceDrying(
        elapsed: const Duration(days: 10),
        temperatureCelsius: 20,
        relativeHumidityPercent: 60,
      );

      expect(dried.stage, HarvestProcessStage.readyForCuring);
      expect(dried.canStartCuring, isTrue);

      final curing = dried.startCuring();
      expect(curing.stage, HarvestProcessStage.curing);
      expect(curing.curing, isNotNull);

      final advanced = curing.advanceCuring(
        elapsed: const Duration(days: 14),
        roomHumidityPercent: 60,
      );
      final stored = advanced.finishCuring();
      final completed = stored.complete();

      expect(stored.stage, HarvestProcessStage.stored);
      expect(completed.stage, HarvestProcessStage.completed);
      expect(
        completed.curing!.elapsedSeconds,
        const Duration(days: 14).inSeconds,
      );
    });

    test('mold exposure marks a batch spoiled and prevents curing', () {
      final spoiled = process().advanceDrying(
        elapsed: const Duration(days: 4),
        temperatureCelsius: 20,
        relativeHumidityPercent: 75,
      );

      expect(spoiled.stage, HarvestProcessStage.spoiled);
      expect(spoiled.canStartCuring, isFalse);
      expect(() => spoiled.startCuring(), throwsStateError);
    });

    test('spoiled harvest can only be disposed as waste', () {
      final spoiled = process().advanceDrying(
        elapsed: const Duration(days: 4),
        temperatureCelsius: 20,
        relativeHumidityPercent: 75,
      );
      final disposed = spoiled.disposeSpoiled();

      expect(disposed.stage, HarvestProcessStage.disposed);
      expect(() => process().disposeSpoiled(), throwsStateError);
    });

    test('rejects invalid lifecycle transitions', () {
      expect(() => process().startCuring(), throwsStateError);
      expect(() => process().finishCuring(), throwsStateError);
      expect(() => process().complete(), throwsStateError);
      expect(
        () => process().advanceCuring(
          elapsed: const Duration(days: 1),
          roomHumidityPercent: 60,
        ),
        throwsStateError,
      );
    });

    test('round-trips the complete lifecycle through save JSON', () {
      final original = process()
          .advanceDrying(
            elapsed: const Duration(days: 10),
            temperatureCelsius: 20,
            relativeHumidityPercent: 60,
          )
          .startCuring()
          .burpJar()
          .advanceCuring(
            elapsed: const Duration(days: 7),
            roomHumidityPercent: 60,
          );

      final restored = HarvestProcess.fromJson(original.toJson());

      expect(restored.id, original.id);
      expect(restored.plantId, original.plantId);
      expect(restored.strainId, original.strainId);
      expect(restored.harvestedAtUtc, original.harvestedAtUtc);
      expect(restored.harvest.dryWeightGrams, original.harvest.dryWeightGrams);
      expect(
        restored.drying.currentWeightGrams,
        original.drying.currentWeightGrams,
      );
      expect(restored.curing!.burpCount, original.curing!.burpCount);
      expect(restored.curing!.qualityFactor, original.curing!.qualityFactor);
      expect(restored.stage, original.stage);
    });

    test('rejects inconsistent persisted stage and drying state', () {
      final json = process().toJson()
        ..['stage'] = HarvestProcessStage.readyForCuring.name;

      expect(() => HarvestProcess.fromJson(json), throwsFormatException);
    });
  });
}

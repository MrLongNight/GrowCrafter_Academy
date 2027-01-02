import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/core/sim/harvest/drying_cure.dart';

void main() {
  group('DryingCure edge cases', () {
    test('mold risk starts at the exact cumulative humidity boundary', () {
      final belowBoundary = DryingBatch.start(
        wetWeightGrams: 200,
        initialQuality: 0.8,
      ).advance(
        elapsed: const Duration(seconds: 259199),
        temperatureCelsius: 20,
        relativeHumidityPercent: 70,
      );
      final atBoundary = belowBoundary.advance(
        elapsed: const Duration(seconds: 1),
        temperatureCelsius: 20,
        relativeHumidityPercent: 70,
      );

      expect(belowBoundary.moldRisk, isFalse);
      expect(atBoundary.moldRisk, isTrue);
    });

    test('completed drying cannot over-dry or reduce mass further', () {
      final batch = DryingBatch.start(
        wetWeightGrams: 200,
        initialQuality: 0.8,
      ).advance(
        elapsed: const Duration(days: 10),
        temperatureCelsius: 20,
        relativeHumidityPercent: 60,
      );

      final afterAdditionalExposure = batch.advance(
        elapsed: const Duration(days: 30),
        temperatureCelsius: 20,
        relativeHumidityPercent: 30,
      );

      expect(batch.isComplete, isTrue);
      expect(afterAdditionalExposure, same(batch));
      expect(afterAdditionalExposure.currentWeightGrams, closeTo(44, 1e-9));
      expect(afterAdditionalExposure.effectiveSeconds, batch.effectiveSeconds);
    });

    test('fast drying reduces quality while remaining within valid bounds', () {
      final fast = DryingBatch.start(
        wetWeightGrams: 200,
        initialQuality: 0.8,
      ).advance(
        elapsed: const Duration(days: 10),
        temperatureCelsius: 20,
        relativeHumidityPercent: 30,
      );

      expect(fast.isComplete, isTrue);
      expect(fast.qualityFactor, lessThan(0.8));
      expect(fast.qualityFactor, inInclusiveRange(0, 1));
    });

    test('long curing has deterministic quality at the same endpoint', () {
      final dried = DryingBatch.start(
        wetWeightGrams: 200,
        initialQuality: 0.7,
      ).advance(
        elapsed: const Duration(days: 10),
        temperatureCelsius: 20,
        relativeHumidityPercent: 60,
      );
      final jar = CuringJar.fromDryingBatch(dried);
      final continuous = jar.advance(
        elapsed: const Duration(days: 56),
        roomHumidityPercent: 60,
      );
      final segmented = jar
          .advance(
            elapsed: const Duration(days: 28),
            roomHumidityPercent: 60,
          )
          .advance(
            elapsed: const Duration(days: 28),
            roomHumidityPercent: 60,
          );

      expect(segmented.elapsedSeconds, continuous.elapsedSeconds);
      expect(segmented.qualityFactor, closeTo(continuous.qualityFactor, 1e-12));
      expect(continuous.qualityFactor, lessThanOrEqualTo(1));
    });
  });
}

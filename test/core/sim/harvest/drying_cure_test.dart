import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/core/sim/harvest/drying_cure.dart';

void main() {
  group('DryingBatch', () {
    test('reaches dry mass endpoint after the target effective duration', () {
      final batch = DryingBatch.start(wetWeightGrams: 200, initialQuality: 0.8)
          .advance(
            elapsed: const Duration(days: 10),
            temperatureCelsius: 20,
            relativeHumidityPercent: 60,
          );

      expect(batch.isComplete, isTrue);
      expect(batch.currentWeightGrams, closeTo(44, 0.001));
    });

    test('high humidity over several days creates mold risk', () {
      final batch = DryingBatch.start(wetWeightGrams: 200, initialQuality: 0.8)
          .advance(
            elapsed: const Duration(days: 4),
            temperatureCelsius: 20,
            relativeHumidityPercent: 75,
          );

      expect(batch.moldRisk, isTrue);
      expect(batch.qualityFactor, lessThan(0.8));
    });


    test('retains mold risk after humidity returns to a safe level', () {
      final batch = DryingBatch.start(wetWeightGrams: 200, initialQuality: 0.8)
          .advance(
            elapsed: const Duration(days: 3),
            temperatureCelsius: 20,
            relativeHumidityPercent: 75,
          )
          .advance(
            elapsed: const Duration(days: 1),
            temperatureCelsius: 20,
            relativeHumidityPercent: 60,
          );

      expect(batch.moldRisk, isTrue);
      expect(batch.qualityFactor, lessThan(0.8));
    });

    test('rejects invalid environment values', () {
      final batch = DryingBatch.start(wetWeightGrams: 100, initialQuality: 0.8);
      expect(
        () => batch.advance(
          elapsed: const Duration(days: 1),
          temperatureCelsius: 20,
          relativeHumidityPercent: 101,
        ),
        throwsArgumentError,
      );
    });
  });

  group('CuringJar', () {
    test('curing improves quality with diminishing returns', () {
      final batch = DryingBatch.start(wetWeightGrams: 200, initialQuality: 0.6)
          .advance(
            elapsed: const Duration(days: 10),
            temperatureCelsius: 20,
            relativeHumidityPercent: 60,
          );
      final jar = CuringJar.fromDryingBatch(batch);
      final short = jar.advance(
        elapsed: const Duration(days: 7),
        roomHumidityPercent: 60,
      );
      final long = jar.advance(
        elapsed: const Duration(days: 56),
        roomHumidityPercent: 60,
      );

      expect(short.qualityFactor, greaterThan(jar.qualityFactor));
      expect(long.qualityFactor, greaterThan(short.qualityFactor));
      expect(long.qualityFactor, lessThanOrEqualTo(1));
    });

    test('burping lowers estimated jar humidity', () {
      final batch = DryingBatch.start(wetWeightGrams: 200, initialQuality: 0.8)
          .advance(
            elapsed: const Duration(days: 10),
            temperatureCelsius: 20,
            relativeHumidityPercent: 60,
          );
      final jar = CuringJar.fromDryingBatch(batch);
      final burped = jar.burpJar();

      expect(burped.burpCount, 1);
      expect(
        burped.humidityAfter(Duration.zero, 60),
        lessThan(jar.humidityAfter(Duration.zero, 60)),
      );
    });

    test('advance is deterministic across equivalent chunks', () {
      final batch = DryingBatch.start(wetWeightGrams: 200, initialQuality: 0.8)
          .advance(
            elapsed: const Duration(days: 10),
            temperatureCelsius: 20,
            relativeHumidityPercent: 60,
          );
      final jar = CuringJar.fromDryingBatch(batch);
      final whole = jar.advance(
        elapsed: const Duration(days: 28),
        roomHumidityPercent: 60,
      );
      final chunked = jar
          .advance(elapsed: const Duration(days: 7), roomHumidityPercent: 60)
          .advance(elapsed: const Duration(days: 21), roomHumidityPercent: 60);

      expect(chunked.elapsedSeconds, whole.elapsedSeconds);
      expect(chunked.qualityFactor, closeTo(whole.qualityFactor, 1e-12));
    });
  });
}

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

    test('round-trips every drying field through JSON', () {
      final original = DryingBatch.start(
        wetWeightGrams: 180,
        initialQuality: 0.73,
      ).advance(
        elapsed: const Duration(days: 3),
        temperatureCelsius: 22,
        relativeHumidityPercent: 68,
      );

      final restored = DryingBatch.fromJson(original.toJson());

      expect(restored.wetWeightGrams, original.wetWeightGrams);
      expect(restored.elapsedSeconds, original.elapsedSeconds);
      expect(restored.effectiveSeconds, original.effectiveSeconds);
      expect(restored.moldExposureSeconds, original.moldExposureSeconds);
      expect(restored.initialQuality, original.initialQuality);
      expect(restored.relativeHumidityPercent, original.relativeHumidityPercent);
      expect(restored.currentWeightGrams, original.currentWeightGrams);
      expect(restored.moldRisk, original.moldRisk);
    });

    test('rejects invalid persisted drying values', () {
      expect(
        () => DryingBatch.fromJson({
          'wetWeightGrams': 100,
          'elapsedSeconds': -1,
          'effectiveSeconds': 0,
          'moldExposureSeconds': 0,
          'initialQuality': 0.8,
          'relativeHumidityPercent': 60,
        }),
        throwsFormatException,
      );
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

    test('round-trips every curing field through JSON', () {
      final dried = DryingBatch.start(
        wetWeightGrams: 200,
        initialQuality: 0.8,
      ).advance(
        elapsed: const Duration(days: 10),
        temperatureCelsius: 20,
        relativeHumidityPercent: 60,
      );
      final original = CuringJar.fromDryingBatch(dried)
          .burpJar()
          .advance(
            elapsed: const Duration(days: 5),
            roomHumidityPercent: 62,
          );

      final restored = CuringJar.fromJson(original.toJson());

      expect(restored.dryWeightGrams, original.dryWeightGrams);
      expect(restored.baseQuality, original.baseQuality);
      expect(restored.elapsedSeconds, original.elapsedSeconds);
      expect(restored.highHumiditySeconds, original.highHumiditySeconds);
      expect(restored.burpOffsetPercent, original.burpOffsetPercent);
      expect(restored.burpCount, original.burpCount);
      expect(restored.qualityFactor, original.qualityFactor);
    });

    test('rejects invalid persisted curing values', () {
      expect(
        () => CuringJar.fromJson({
          'dryWeightGrams': 20,
          'baseQuality': 1.2,
          'elapsedSeconds': 0,
          'highHumiditySeconds': 0,
          'burpOffsetPercent': 0,
          'burpCount': 0,
        }),
        throwsFormatException,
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

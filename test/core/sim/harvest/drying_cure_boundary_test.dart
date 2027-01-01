import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/core/config/harvest_config.dart';
import 'package:growcrafter_academy/core/sim/harvest/drying_cure.dart';

void main() {
  group('DryingBatch boundary regressions', () {
    for (final humidity in <double>[60, 75]) {
      test(
        'one 24-hour step matches 1,440 one-minute steps at ${humidity.toInt()}% RH',
        () {
          final initial = DryingBatch.start(
            wetWeightGrams: 200,
            initialQuality: 0.8,
          );
          final whole = initial.advance(
            elapsed: Duration(hours: 24),
            temperatureCelsius: 20,
            relativeHumidityPercent: humidity,
          );
          var chunked = initial;
          for (var minute = 0; minute < 1440; minute++) {
            chunked = chunked.advance(
              elapsed: Duration(minutes: 1),
              temperatureCelsius: 20,
              relativeHumidityPercent: humidity,
            );
          }

          expect(chunked.elapsedSeconds, whole.elapsedSeconds);
          expect(
            chunked.effectiveSeconds,
            closeTo(whole.effectiveSeconds, 1e-9),
          );
          expect(chunked.moldExposureSeconds, whole.moldExposureSeconds);
          expect(chunked.qualityFactor, closeTo(whole.qualityFactor, 1e-12));
          expect(
            chunked.currentWeightGrams,
            closeTo(whole.currentWeightGrams, 1e-9),
          );
          expect(chunked.moldRisk, whole.moldRisk);
        },
      );
    }

    test('mold risk begins exactly at the configured exposure threshold', () {
      final oneSecondBelow =
          DryingBatch.start(wetWeightGrams: 200, initialQuality: 0.8).advance(
            elapsed: Duration(seconds: harvestDryingMoldDelaySeconds - 1),
            temperatureCelsius: 20,
            relativeHumidityPercent: 75,
          );

      expect(
        oneSecondBelow.moldExposureSeconds,
        harvestDryingMoldDelaySeconds - 1,
      );
      expect(oneSecondBelow.moldRisk, isFalse);

      final atThreshold = oneSecondBelow.advance(
        elapsed: const Duration(seconds: 1),
        temperatureCelsius: 20,
        relativeHumidityPercent: 75,
      );

      expect(atThreshold.moldExposureSeconds, harvestDryingMoldDelaySeconds);
      expect(atThreshold.moldRisk, isTrue);
    });

    test('advancing a completed batch is idempotent', () {
      final completed =
          DryingBatch.start(wetWeightGrams: 200, initialQuality: 0.8).advance(
            elapsed: const Duration(days: 10),
            temperatureCelsius: 20,
            relativeHumidityPercent: 60,
          );

      expect(completed.isComplete, isTrue);
      final afterCompletion = completed.advance(
        elapsed: const Duration(hours: 24),
        temperatureCelsius: 25,
        relativeHumidityPercent: 75,
      );

      expect(identical(afterCompletion, completed), isTrue);
      expect(afterCompletion.toJson(), completed.toJson());
    });
  });
}

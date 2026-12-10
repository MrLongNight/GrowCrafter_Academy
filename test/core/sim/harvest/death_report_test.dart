import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/core/events/game_event.dart';
import 'package:growcrafter_academy/core/sim/harvest/death_report.dart';

void main() {
  group('DeathTimelinePoint', () {
    test('rejects invalid normalized environmental values', () {
      expect(
        () => DeathTimelinePoint(
          timeSeconds: 1,
          moisturePercent: 101,
          temperatureCelsius: 22,
          humidityPercent: 50,
          stressPercent: 20,
        ),
        throwsArgumentError,
      );
    });
  });

  group('DeathReport', () {
    test('keeps recent timeline, top three factors and lesson links', () {
      final report = DeathReport.create(
        event: const PlantDied(
          cause: PlantDeathCause.mold,
          contributingFactors: [
            'moldPressure',
            'highHumidity',
            'underwatering',
            'heatStress',
          ],
        ),
        deathTimeSeconds: 10 * 86400,
        timeline: [
          DeathTimelinePoint(
            timeSeconds: 1,
            moisturePercent: 50,
            temperatureCelsius: 22,
            humidityPercent: 55,
            stressPercent: 10,
          ),
          DeathTimelinePoint(
            timeSeconds: 9 * 86400,
            moisturePercent: 40,
            temperatureCelsius: 24,
            humidityPercent: 80,
            stressPercent: 70,
          ),
          DeathTimelinePoint(
            timeSeconds: 10 * 86400,
            moisturePercent: 30,
            temperatureCelsius: 25,
            humidityPercent: 85,
            stressPercent: 90,
          ),
        ],
      );

      expect(report.cause, PlantDeathCause.mold);
      expect(report.timeline, hasLength(2));
      expect(report.timeline.first.timeSeconds, 9 * 86400);
      expect(report.contributingFactors, [
        'moldPressure',
        'highHumidity',
        'underwatering',
      ]);
      expect(report.recommendations, hasLength(2));
      expect(
        report.recommendations.first.contentId,
        'indoor_basics_climate_weather',
      );
      expect(
        report.recommendations.last.contentId,
        'indoor_basics_watering',
      );
    });

    test('uses the event learning link when supplied', () {
      final report = DeathReport.create(
        event: const PlantDied(
          cause: PlantDeathCause.heat,
          learnLinkId: 'custom_climate_lesson',
        ),
        deathTimeSeconds: 100,
      );

      expect(report.recommendations.single.contentId, 'custom_climate_lesson');
    });

    test('uses cause fallback when there are no contributing factors', () {
      final report = DeathReport.create(
        event: const PlantDied(cause: PlantDeathCause.rootRot),
        deathTimeSeconds: 100,
      );

      expect(
        report.recommendations.single.contentId,
        'indoor_basics_watering',
      );
    });

    test('rejects negative death time', () {
      expect(
        () => DeathReport.create(
          event: const PlantDied(cause: PlantDeathCause.other),
          deathTimeSeconds: -1,
        ),
        throwsArgumentError,
      );
    });
  });
}

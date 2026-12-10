import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/core/sim/harvest/harvest_calculator.dart';
import 'package:growcrafter_academy/core/sim/harvest/harvest_report.dart';

void main() {
  const harvest = HarvestResult(
    wetWeightGrams: 200,
    dryWeightGrams: 44,
    qualityFactor: 0.5,
    lightEnergyFactor: 1,
    careYieldFactor: 0.8,
    stressFactor: 0.9,
    potSizeFactor: 1,
    plantDensityFactor: 1,
    ripenessYieldFactor: 0.9,
  );

  group('QualityBreakdown', () {
    test('weights six components into a score from zero to one hundred', () {
      QualityBreakdown all(double value) => QualityBreakdown(
        genetics: value,
        care: value,
        harvestTiming: value,
        dryCure: value,
        cleanliness: value,
        equipment: value,
      );
      expect(all(1).score, 100);
      expect(all(1).stars, 5);
      expect(all(0).score, 0);
      expect(all(0).stars, 1);
      expect(all(0.4).stars, 2);
      expect(all(0.55).stars, 3);
      expect(all(0.7).stars, 4);
      expect(all(0.85).stars, 5);
    });

    test('rejects values outside the normalized range', () {
      expect(
        () => QualityBreakdown(
          genetics: 1.1,
          care: 0.5,
          harvestTiming: 0.5,
          dryCure: 0.5,
          cleanliness: 0.5,
          equipment: 0.5,
        ),
        throwsArgumentError,
      );
    });
  });

  group('HarvestReport', () {
    test('recommends lessons for weak components and detected issues', () {
      final report = HarvestReport.create(
        harvest: harvest,
        quality: QualityBreakdown(
          genetics: 0.9,
          care: 0.4,
          harvestTiming: 0.9,
          dryCure: 0.3,
          cleanliness: 0.9,
          equipment: 0.9,
        ),
        totalDuration: const Duration(days: 100),
        issues: [HarvestIssue.humidDrying, HarvestIssue.poorCare],
        errors: ['humid_drying'],
      );
      expect(report.score, inInclusiveRange(0, 100));
      expect(report.stars, inInclusiveRange(1, 5));
      expect(report.recommendations.map((item) => item.contentId), [
        HarvestLearningIds.dryCure,
        HarvestLearningIds.care,
      ]);
      expect(report.wetWeightGrams, 200);
      expect(report.dryWeightGrams, 44);
      expect(report.errors, ['humid_drying']);
    });

    test('deduplicates recommendations linked by both component and issue', () {
      final report = HarvestReport.create(
        harvest: harvest,
        quality: QualityBreakdown(
          genetics: 1,
          care: 1,
          harvestTiming: 1,
          dryCure: 0.2,
          cleanliness: 1,
          equipment: 1,
        ),
        totalDuration: Duration.zero,
        issues: [HarvestIssue.humidCuring, HarvestIssue.fastDrying],
      );
      expect(report.recommendations, hasLength(1));
      expect(
        report.recommendations.single.contentId,
        HarvestLearningIds.dryCure,
      );
    });

    test('rejects a negative report duration', () {
      expect(
        () => HarvestReport.create(
          harvest: harvest,
          quality: QualityBreakdown(
            genetics: 1,
            care: 1,
            harvestTiming: 1,
            dryCure: 1,
            cleanliness: 1,
            equipment: 1,
          ),
          totalDuration: const Duration(seconds: -1),
        ),
        throwsArgumentError,
      );
    });
  });
}

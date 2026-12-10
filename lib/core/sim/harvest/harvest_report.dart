import 'package:growcrafter_academy/core/config/harvest_config.dart';
import 'package:growcrafter_academy/core/sim/harvest/harvest_calculator.dart';

/// The six independently explainable parts of a harvest quality score.
enum HarvestQualityComponent { genetics, care, harvestTiming, dryCure, cleanliness, equipment }

/// Issues that can attach a focused lesson to the harvest report.
enum HarvestIssue { humidDrying, fastDrying, humidCuring, poorCare, highStress, earlyHarvest, lateHarvest, cleanliness }

/// Stable learning-content links used by the MVP harvest report.
abstract final class HarvestLearningIds {
  static const String genetics = 'indoor_basics_seeds_genetics';
  static const String care = 'indoor_basics_care';
  static const String harvestTiming = 'indoor_basics_harvest_timing';
  static const String dryCure = 'indoor_basics_harvest_post_harvest';
  static const String cleanliness = 'indoor_basics_harvest_cleanliness';
  static const String equipment = 'indoor_basics_climate_equipment';
}

/// Immutable normalized component scores; every value must be in [0, 1].
final class QualityBreakdown {
  factory QualityBreakdown({
    required double genetics,
    required double care,
    required double harvestTiming,
    required double dryCure,
    required double cleanliness,
    required double equipment,
  }) {
    final values = [genetics, care, harvestTiming, dryCure, cleanliness, equipment];
    if (values.any((value) => !value.isFinite || value < 0 || value > 1)) {
      throw ArgumentError('Quality components must be finite values from 0 to 1.');
    }
    return QualityBreakdown._(
      genetics: genetics,
      care: care,
      harvestTiming: harvestTiming,
      dryCure: dryCure,
      cleanliness: cleanliness,
      equipment: equipment,
    );
  }

  const QualityBreakdown._({
    required this.genetics,
    required this.care,
    required this.harvestTiming,
    required this.dryCure,
    required this.cleanliness,
    required this.equipment,
  });

  final double genetics;
  final double care;
  final double harvestTiming;
  final double dryCure;
  final double cleanliness;
  final double equipment;

  /// Component values in stable presentation order.
  Map<HarvestQualityComponent, double> get components => Map.unmodifiable({
    HarvestQualityComponent.genetics: genetics,
    HarvestQualityComponent.care: care,
    HarvestQualityComponent.harvestTiming: harvestTiming,
    HarvestQualityComponent.dryCure: dryCure,
    HarvestQualityComponent.cleanliness: cleanliness,
    HarvestQualityComponent.equipment: equipment,
  });

  /// Weighted, rounded quality score from 0 to 100.
  int get score => (
    (genetics * harvestScoreGeneticsWeight +
        care * harvestScoreCareWeight +
        harvestTiming * harvestScoreTimingWeight +
        dryCure * harvestScoreDryCureWeight +
        cleanliness * harvestScoreCleanlinessWeight +
        equipment * harvestScoreEquipmentWeight) * 100
  ).round();

  /// One to five stars using centralized score thresholds.
  int get stars {
    if (score >= harvestScoreFiveStarMinimum) return 5;
    if (score >= harvestScoreFourStarMinimum) return 4;
    if (score >= harvestScoreThreeStarMinimum) return 3;
    if (score >= harvestScoreTwoStarMinimum) return 2;
    return 1;
  }
}

/// One targeted lesson recommendation with its triggering reason.
final class HarvestLearningRecommendation {
  const HarvestLearningRecommendation({required this.contentId, required this.reason});
  final String contentId;
  final String reason;
}

/// Immutable, explainable summary of a completed harvest.
final class HarvestReport {
  factory HarvestReport.create({
    required HarvestResult harvest,
    required QualityBreakdown quality,
    required Duration totalDuration,
    List<HarvestIssue> issues = const [],
    List<String> errors = const [],
  }) {
    if (totalDuration.isNegative) throw ArgumentError.value(totalDuration, 'totalDuration');
    final recommendations = <HarvestLearningRecommendation>[];
    final seen = <String>{};
    void add(String id, String reason) {
      if (seen.add(id)) recommendations.add(HarvestLearningRecommendation(contentId: id, reason: reason));
    }
    for (final entry in quality.components.entries) {
      if (entry.value < harvestScoreRecommendationThreshold) {
        add(_contentIdFor(entry.key), 'weak_${entry.key.name}');
      }
    }
    for (final issue in issues) {
      final id = _issueRecommendations[issue];
      if (id != null) add(id, 'issue_${issue.name}');
    }
    return HarvestReport._(
      wetWeightGrams: harvest.wetWeightGrams,
      dryWeightGrams: harvest.dryWeightGrams,
      totalDuration: totalDuration,
      quality: quality,
      errors: List.unmodifiable(errors),
      recommendations: List.unmodifiable(recommendations),
    );
  }

  const HarvestReport._({
    required this.wetWeightGrams,
    required this.dryWeightGrams,
    required this.totalDuration,
    required this.quality,
    required this.errors,
    required this.recommendations,
  });

  static const Map<HarvestIssue, String> _issueRecommendations = {
    HarvestIssue.humidDrying: HarvestLearningIds.dryCure,
    HarvestIssue.fastDrying: HarvestLearningIds.dryCure,
    HarvestIssue.humidCuring: HarvestLearningIds.dryCure,
    HarvestIssue.poorCare: HarvestLearningIds.care,
    HarvestIssue.highStress: HarvestLearningIds.care,
    HarvestIssue.earlyHarvest: HarvestLearningIds.harvestTiming,
    HarvestIssue.lateHarvest: HarvestLearningIds.harvestTiming,
    HarvestIssue.cleanliness: HarvestLearningIds.cleanliness,
  };

  static String _contentIdFor(HarvestQualityComponent component) => switch (component) {
    HarvestQualityComponent.genetics => HarvestLearningIds.genetics,
    HarvestQualityComponent.care => HarvestLearningIds.care,
    HarvestQualityComponent.harvestTiming => HarvestLearningIds.harvestTiming,
    HarvestQualityComponent.dryCure => HarvestLearningIds.dryCure,
    HarvestQualityComponent.cleanliness => HarvestLearningIds.cleanliness,
    HarvestQualityComponent.equipment => HarvestLearningIds.equipment,
  };

  final double wetWeightGrams;
  final double dryWeightGrams;
  final Duration totalDuration;
  final QualityBreakdown quality;
  final List<String> errors;
  /// Deduplicated lesson links, weakest components first.
  final List<HarvestLearningRecommendation> recommendations;
  int get score => quality.score;
  int get stars => quality.stars;
}

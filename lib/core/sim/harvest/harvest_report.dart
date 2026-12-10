import 'package:growcrafter_academy/core/config/harvest_config.dart';
import 'package:growcrafter_academy/core/sim/harvest/harvest_calculator.dart';
import 'package:growcrafter_academy/core/sim/harvest/quality_breakdown.dart';

export 'package:growcrafter_academy/core/sim/harvest/quality_breakdown.dart';

/// One targeted lesson recommendation with its triggering reason.
final class HarvestLearningRecommendation {
  //// Creates a recommendation with a stable content link and reason key.
  const HarvestLearningRecommendation({
    required this.contentId,
    required this.reason,
  });

  /// Stable learning-content identifier.
  final String contentId;

  /// Localizable reason key describing the trigger.
  final String reason;
}

/// Immutable, explainable summary of a completed harvest.
final class HarvestReport {
  //// Builds a report from quality components and the harvest calculation.
  factory HarvestReport.create({
    required HarvestResult harvest,
    required QualityBreakdown quality,
    required Duration totalDuration,
    List<HarvestIssue> issues = const [],
    List<String> errors = const [],
  }) {
    if (totalDuration.isNegative) {
      throw ArgumentError.value(totalDuration, 'totalDuration');
    }
    final recommendations = <HarvestLearningRecommendation>[];
    final seen = <String>{};
    void add(String id, String reason) {
      if (seen.add(id)) {
        recommendations.add(
          HarvestLearningRecommendation(contentId: id, reason: reason),
        );
      }
    }

    final weakestFirst = quality.components.entries.toList()
      ..sort((left, right) => left.value.compareTo(right.value));
    for (final entry in weakestFirst) {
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

  static String _contentIdFor(HarvestQualityComponent component) =>
      switch (component) {
        HarvestQualityComponent.genetics => HarvestLearningIds.genetics,
        HarvestQualityComponent.care => HarvestLearningIds.care,
        HarvestQualityComponent.harvestTiming =>
          HarvestLearningIds.harvestTiming,
        HarvestQualityComponent.dryCure => HarvestLearningIds.dryCure,
        HarvestQualityComponent.cleanliness => HarvestLearningIds.cleanliness,
        HarvestQualityComponent.equipment => HarvestLearningIds.equipment,
      };

  /// Estimated wet harvest mass in grams.
  final double wetWeightGrams;

  /// Estimated dry harvest mass in grams.
  final double dryWeightGrams;

  /// Total simulated time from grow start through curing.
  final Duration totalDuration;

  /// Component-level quality breakdown.
  final QualityBreakdown quality;

  /// Stable issue keys collected during the grow.
  final List<String> errors;

  /// Deduplicated lesson links, weakest components first.
  final List<HarvestLearningRecommendation> recommendations;

  /// Final score from 0 to 100.
  int get score => quality.score;

  /// Final rating from one to five stars.
  int get stars => quality.stars;
}

// coverage: declaration-only
/// Reference wet mass for the baseline in-game equipment profile.
const double harvestReferenceWetWeightGrams = 160;

/// Fraction of wet harvest mass retained after the abstract drying process.
const double harvestDryWeightRatio = 0.22;

/// Baseline lamp power used to normalize delivered in-game light energy.
const double harvestReferenceLampPowerWatts = 100;

/// Baseline lamp efficiency used to normalize delivered in-game light energy.
const double harvestReferenceLampEfficiency = 0.4;

/// Baseline daily light hours used to normalize delivered in-game light energy.
const double harvestReferenceDailyLightHours = 18;

/// Baseline illuminated coverage fraction used for light normalization.
const double harvestReferenceCoverageFraction = 0.8;

/// Baseline simulated grow duration used for light-energy normalization.
const double harvestReferenceGrowDays = 70;

/// Lower bound for the normalized light-energy yield factor.
const double harvestMinimumLightFactor = 0.35;

/// Upper bound for the normalized light-energy yield factor.
const double harvestMaximumLightFactor = 1.75;

/// Reference pot volume for the pot-size yield adjustment.
const double harvestReferencePotSizeLiters = 10;

/// Exponent used to soften the pot-volume yield adjustment.
const double harvestPotSizeExponent = 0.25;

/// Lower bound for the pot-size yield factor.
const double harvestMinimumPotSizeFactor = 0.7;

/// Upper bound for the pot-size yield factor.
const double harvestMaximumPotSizeFactor = 1.3;

/// Yield reduction for every additional plant sharing the same grow area.
const double harvestPlantCrowdingPenaltyPerAdditionalPlant = 0.08;

/// Minimum yield factor when no time was spent in optimal care ranges.
const double harvestMinimumCareYieldFactor = 0.45;

/// Neutral optimal-care estimate for legacy saves without phase totals.
const double harvestUnknownCareAdherence = 0.5;

/// Maximum fraction of yield lost at the highest accumulated stress.
const double harvestStressYieldPenalty = 0.6;

/// Normalized ripeness value at which the harvest model peaks.
const double harvestOptimalRipeness = 0.65;

/// Maximum yield reduction at the edge of the normalized ripeness range.
const double harvestRipenessYieldPenalty = 0.2;

/// Maximum quality reduction at the edge of the normalized ripeness range.
const double harvestRipenessQualityPenalty = 0.65;

/// Relative importance of seed-stage care in the overall care history.
const double harvestSeedCareWeight = 0.05;

/// Relative importance of germination-stage care in the overall care history.
const double harvestGerminationCareWeight = 0.05;

/// Relative importance of seedling-stage care in the overall care history.
const double harvestSeedlingCareWeight = 0.1;

/// Relative importance of vegetative-stage care in the overall care history.
const double harvestVegetativeCareWeight = 0.25;

/// Relative importance of preflower-stage care in the overall care history.
const double harvestPreflowerCareWeight = 0.1;

/// Relative importance of flowering-stage care in the overall care history.
const double harvestFloweringCareWeight = 0.45;

/// Quality contribution assigned to optimal-care adherence.
const double harvestCareQualityWeight = 0.45;

/// Quality contribution assigned to remaining plant health and stress.
const double harvestStressQualityWeight = 0.25;

/// Quality contribution assigned to harvest ripeness.
const double harvestRipenessQualityWeight = 0.3;

/// Sum of the configured quality contribution weights.
const double harvestQualityWeightTotal =
    harvestCareQualityWeight +
    harvestStressQualityWeight +
    harvestRipenessQualityWeight;

/// Number of simulation seconds in one in-game day.
const double harvestSecondsPerDay = 86400;

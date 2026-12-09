// coverage: declaration-only
/// Lowest accepted germination probability before condition bonuses.
const double minimumGerminationProbability = 0.85;

/// Highest germination probability under ideal simulated conditions.
const double maximumGerminationProbability = 0.95;

/// Temperature target for the abstract germination model.
const double germinationTargetTemperatureCelsius = 24;

/// Temperature deviation that reduces the warmth score to zero.
const double germinationTemperatureToleranceCelsius = 4;

/// Moisture target for the abstract germination model.
const double germinationTargetMoisturePercent = 75;

/// Moisture deviation that reduces the moisture score to zero.
const double germinationMoistureTolerancePercent = 25;

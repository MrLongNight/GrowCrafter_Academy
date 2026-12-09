// coverage: declaration-only
/// Normalized plant moisture consumed per simulation minute at baseline size.
const double plantBaseWaterConsumption = 0.0008;

/// Normalized nutrient consumption per simulation minute.
const double plantBaseNutrientConsumption = 0.00025;

/// Maximum plant size increment per minute under ideal game conditions.
const double plantMaximumGrowthPerMinute = 0.00012;

/// Stress increase per minute for each unit of environmental mismatch.
const double plantStressGainPerMinute = 0.018;

/// Stress recovery per minute while all modeled conditions are favorable.
const double plantStressRecoveryPerMinute = 0.01;

/// Root health loss per minute while substrate remains waterlogged.
const double plantRootDamagePerMinute = 0.025;

/// Plant health loss per minute while severe stress persists.
const double plantHealthDamagePerMinute = 0.012;

/// Simulation age thresholds for the first three growth transitions.
const int plantSeedGerminationSeconds = 86400;
const int plantGerminationSeedlingSeconds = 259200;
const int plantSeedlingVegetativeSeconds = 864000;

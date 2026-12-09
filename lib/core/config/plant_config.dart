// coverage: declaration-only
/// Normalized plant moisture consumed per simulation minute at baseline size.
const double plantBaseWaterConsumption = 0.0065;

/// Normalized nutrient consumption per simulation minute.
const double plantBaseNutrientConsumption = 0.00025;

/// Maximum plant size increment per minute under ideal game conditions.
const double plantMaximumGrowthPerMinute = 0.00012;

/// Stress increase per minute for each unit of environmental mismatch.
const double plantStressGainPerMinute = 0.04;

/// Stress recovery per minute while all modeled conditions are favorable.
const double plantStressRecoveryPerMinute = 0.01;

/// Root health loss per minute while substrate remains waterlogged.
const double plantRootDamagePerMinute = 0.025;

/// Plant health loss per minute while severe stress persists.
const double plantHealthDamagePerMinute = 0.06;

/// Simulation age thresholds for the first three growth transitions.
const int plantSeedGerminationSeconds = 86400;
const int plantGerminationSeedlingSeconds = 259200;
const int plantSeedlingVegetativeSeconds = 864000;

/// Reference pot size used to normalize per-minute water consumption.
const double plantReferencePotSizeLiters = 10;

/// Lower clamp for the water-use adjustment from pot size.
const double plantMinimumPotWaterFactor = 0.5;

/// Upper clamp for the water-use adjustment from pot size.
const double plantMaximumPotWaterFactor = 2;

/// Initial nutrient reserve for the light substrate preset.
const double plantLightSubstrateInitialNutrients = 45;

/// Initial nutrient reserve for the pre-fertilized substrate preset.
const double plantPreFertilizedSubstrateInitialNutrients = 75;

/// Age in seconds at which an auto variety enters flowering.
const int plantAutoFloweringAgeSeconds = 14 * 86400;

/// Maximum daily light hours that trigger photoperiod flowering.
const double plantPhotoperiodFloweringHours = 12;

/// Maximum number of plant slots in the MVP room.
const int plantSlotCount = 3;

/// Reference temperature targets by growth phase in degrees Celsius.
const double plantGerminationTargetTemperatureCelsius = 24;
const double plantSeedlingTargetTemperatureCelsius = 24;
const double plantVegetativeTargetTemperatureCelsius = 25;
const double plantFloweringTargetTemperatureCelsius = 23;

/// Reference humidity targets by growth phase in percent.
const double plantGerminationTargetHumidityPercent = 75;
const double plantSeedlingTargetHumidityPercent = 75;
const double plantVegetativeTargetHumidityPercent = 58;
const double plantFloweringTargetHumidityPercent = 45;

/// Temperature bounds that add environmental stress.
const double plantLowTemperatureStressCelsius = 16;
const double plantHighTemperatureStressCelsius = 30;

/// Relative humidity bounds that add environmental stress.
const double plantLowHumidityStressPercent = 25;
const double plantHighHumidityStressPercent = 80;

/// Moisture boundaries that add stress.
const double plantLowMoistureStressPercent = 25;
const double plantHighMoistureStressPercent = 88;

/// Nutrient boundaries that add stress.
const double plantLowNutrientStressPercent = 18;
const double plantHighNutrientStressPercent = 92;

/// Light-factor boundaries that add stress.
const double plantLowLightStressFactor = 0.35;
const double plantHighLightStressFactor = 1.5;

/// Optimal moisture and nutrient centers used by the growth model.
const double plantOptimalMoisturePercent = 58;
const double plantOptimalNutrientPercent = 55;

/// Fixed offsets and multipliers used by water and nutrient consumption.
const double plantBaseWaterUseOffset = 1.0;
const double plantBaseNutrientUseOffset = 0.5;
const double plantTemperatureWaterRangeCelsius = 15;
const double plantTemperatureWaterDivisor = 30;
const double plantHumidityWaterOffset = 0.7;
const double plantLightWaterOffset = 0.5;
const double plantRootRecoveryFactor = 0.25;
const double plantHealthRecoveryFactor = 0.2;

/// Growth-response radii around phase-specific climate targets.
const double plantMoistureGrowthTolerance = 45;
const double plantNutrientGrowthTolerance = 55;
const double plantTemperatureGrowthToleranceCelsius = 12;
const double plantHumidityGrowthTolerancePercent = 45;

/// Relative stress contribution of each modeled environmental mismatch.
const double plantMoistureStressWeight = 1;
const double plantNutrientStressWeight = 0.8;
const double plantTemperatureStressWeight = 1;
const double plantLowHumidityStressWeight = 0.8;
const double plantHighHumidityStressWeight = 0.05;
const double plantLightStressWeight = 0.7;

/// Nutrient-use multipliers by growth phase.
const double plantSeedNutrientMultiplier = 0.2;
const double plantGerminationNutrientMultiplier = 0.2;
const double plantSeedlingNutrientMultiplier = 0.5;
const double plantVegetativeNutrientMultiplier = 1;
const double plantPreflowerNutrientMultiplier = 1;
const double plantFloweringNutrientMultiplier = 1.15;
const double plantRipeNutrientMultiplier = 0.2;

/// Substrate pH center and tolerance used by the growth model.
const double plantOptimalSubstratePh = 6.4;
const double plantSubstratePhGrowthTolerance = 1.5;

/// Substrate pH bounds that add stress.
const double plantLowSubstratePhStress = 5.5;
const double plantHighSubstratePhStress = 7.5;
const double plantSubstratePhStressWeight = 0.8;

/// Relative humidity above which flowering plants gain mold pressure.
const double moldHumidityThresholdPercent = 85;

/// Air-exchange effectiveness below which mold pressure can develop.
const double moldMaximumAirExchangeForRisk = 0.35;

/// Maximum deterministic mold probability per simulation minute.
const double moldMaximumProbabilityPerMinute = 0.1;

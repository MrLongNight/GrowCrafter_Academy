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

/// Configured plant germination seedling seconds.
const int plantGerminationSeedlingSeconds = 259200;

/// Configured plant seedling vegetative seconds.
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

/// Configured plant seedling target temperature celsius.
const double plantSeedlingTargetTemperatureCelsius = 24;

/// Configured plant vegetative target temperature celsius.
const double plantVegetativeTargetTemperatureCelsius = 25;

/// Configured plant flowering target temperature celsius.
const double plantFloweringTargetTemperatureCelsius = 23;

/// Reference humidity targets by growth phase in percent.
const double plantGerminationTargetHumidityPercent = 75;

/// Configured plant seedling target humidity percent.
const double plantSeedlingTargetHumidityPercent = 75;

/// Configured plant vegetative target humidity percent.
const double plantVegetativeTargetHumidityPercent = 58;

/// Configured plant flowering target humidity percent.
const double plantFloweringTargetHumidityPercent = 45;

/// Temperature bounds that add environmental stress.
const double plantLowTemperatureStressCelsius = 16;

/// Configured plant upper temperature stress celsius.
const double plantUpperTemperatureStressCelsius = 30;

/// Relative humidity bounds that add environmental stress.
const double plantLowHumidityStressPercent = 25;

/// Configured plant upper humidity stress percent.
const double plantUpperHumidityStressPercent = 80;

/// Moisture boundaries that add stress.
const double plantLowMoistureStressPercent = 25;

/// Configured plant upper moisture stress percent.
const double plantUpperMoistureStressPercent = 88;

/// Nutrient boundaries that add stress.
const double plantLowNutrientStressPercent = 18;

/// Configured plant upper nutrient stress percent.
const double plantUpperNutrientStressPercent = 92;

/// Light-factor boundaries that add stress.
const double plantLowLightStressFactor = 0.35;

/// Configured plant upper light stress factor.
const double plantUpperLightStressFactor = 1.5;

/// Optimal moisture and nutrient centers used by the growth model.
const double plantOptimalMoisturePercent = 58;

/// Configured plant optimal nutrient percent.
const double plantOptimalNutrientPercent = 55;

/// Fixed offsets and multipliers used by water and nutrient consumption.
const double plantBaseWaterUseOffset = 1;

/// Configured plant base nutrient use offset.
const double plantBaseNutrientUseOffset = 0.5;

/// Configured plant temperature water range celsius.
const double plantTemperatureWaterRangeCelsius = 15;

/// Configured plant temperature water divisor.
const double plantTemperatureWaterDivisor = 30;

/// Configured plant humidity water offset.
const double plantHumidityWaterOffset = 0.7;

/// Configured plant light water offset.
const double plantLightWaterOffset = 0.5;

/// Configured plant root recovery factor.
const double plantRootRecoveryFactor = 0.25;

/// Configured plant health recovery factor.
const double plantHealthRecoveryFactor = 0.2;

/// Growth-response radii around phase-specific climate targets.
const double plantMoistureGrowthTolerance = 45;

/// Configured plant nutrient growth tolerance.
const double plantNutrientGrowthTolerance = 55;

/// Configured plant temperature growth tolerance celsius.
const double plantTemperatureGrowthToleranceCelsius = 12;

/// Configured plant humidity growth tolerance percent.
const double plantHumidityGrowthTolerancePercent = 45;

/// Relative stress contribution of each modeled environmental mismatch.
const double plantMoistureStressWeight = 1;

/// Configured plant nutrient stress weight.
const double plantNutrientStressWeight = 0.8;

/// Configured plant temperature stress weight.
const double plantTemperatureStressWeight = 1;

/// Configured plant low humidity stress weight.
const double plantLowHumidityStressWeight = 0.8;

/// Configured plant upper humidity stress weight.
const double plantUpperHumidityStressWeight = 0.05;

/// Configured plant light stress weight.
const double plantLightStressWeight = 0.7;

/// Nutrient-use multipliers by growth phase.
const double plantSeedNutrientMultiplier = 0.2;

/// Configured plant germination nutrient multiplier.
const double plantGerminationNutrientMultiplier = 0.2;

/// Configured plant seedling nutrient multiplier.
const double plantSeedlingNutrientMultiplier = 0.5;

/// Configured plant vegetative nutrient multiplier.
const double plantVegetativeNutrientMultiplier = 1;

/// Configured plant preflower nutrient multiplier.
const double plantPreflowerNutrientMultiplier = 1;

/// Configured plant flowering nutrient multiplier.
const double plantFloweringNutrientMultiplier = 1.15;

/// Configured plant ripe nutrient multiplier.
const double plantRipeNutrientMultiplier = 0.2;

/// Substrate pH center and tolerance used by the growth model.
const double plantOptimalSubstratePh = 6.4;

/// Configured plant substrate ph growth tolerance.
const double plantSubstratePhGrowthTolerance = 1.5;

/// Substrate pH bounds that add stress.
const double plantLowSubstratePhStress = 5.5;

/// Configured plant upper substrate ph stress.
const double plantUpperSubstratePhStress = 7.5;

/// Configured plant substrate ph stress weight.
const double plantSubstratePhStressWeight = 0.8;

/// Relative humidity above which flowering plants gain mold pressure.
const double moldHumidityThresholdPercent = 85;

/// Air-exchange effectiveness below which mold pressure can develop.
const double moldMaximumAirExchangeForRisk = 0.35;

/// Maximum deterministic mold probability per simulation minute.
const double moldMaximumProbabilityPerMinute = 0.1;

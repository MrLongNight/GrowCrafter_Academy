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

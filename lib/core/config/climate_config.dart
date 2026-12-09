// coverage: declaration-only
/// Default room temperature used by the initial simulation state.
const double initialRoomTemperatureCelsius = 22;

/// Default room relative humidity used by the initial simulation state.
const double initialRoomHumidityPercent = 55;

/// Lowest accepted baseline room temperature in degrees Celsius.
const double minimumRoomTemperatureCelsius = -10;

/// Highest accepted baseline room temperature in degrees Celsius.
const double maximumRoomTemperatureCelsius = 60;

/// Maximum and minimum values accepted by climate simulation outputs.
const double minimumClimateTemperatureCelsius = -10;
const double maximumClimateTemperatureCelsius = 60;
const double minimumClimateHumidityPercent = 0;
const double maximumClimateHumidityPercent = 100;

/// Room temperature daily swing amplitude in degrees Celsius.
const double roomDailyTemperatureAmplitudeCelsius = 1.8;

/// Room humidity daily swing amplitude in percentage points.
const double roomDailyHumidityAmplitudePercent = 4;

/// Optional seasonal temperature swing amplitude in degrees Celsius.
const double roomSeasonalTemperatureAmplitudeCelsius = 3;

/// Portion of retained lamp heat removed by effective ventilation.
const double climateVentilationHeatRelief = 0.8;

/// Cooling contribution from internal air circulation.
const double climateCirculationCooling = 0.15;

/// Portion of excess humidity moderated by effective ventilation.
const double climateVentilationHumidityRelief = 0.35;

/// Reference humidity used by the abstract ventilation model.
const double climateTargetHumidityPercent = 55;

/// Humidity contribution per normalized plant transpiration unit.
const double climateTranspirationHumidityGain = 12;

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

/// Relative humidity above which flowering plants can accumulate mold pressure.
const double moldHumidityThresholdPercent = 75;

/// Air-exchange effectiveness below which mold pressure can accumulate.
const double moldMaximumAirExchangeForRisk = 0.35;

/// Maximum per-minute mold probability before strain susceptibility is applied.
const double moldMaximumProbabilityPerMinute = 0.1;

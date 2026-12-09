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

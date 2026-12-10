// coverage: declaration-only
/// Moisture below this value can produce drooping symptoms.
const double diagnosisDryMoistureThreshold = 30;

/// Moisture above this value can also produce drooping symptoms.
const double diagnosisWetMoistureThreshold = 88;

/// Nutrient reserve below this value can show lower-leaf yellowing.
const double diagnosisLowNutrientThreshold = 18;

/// Nutrient reserve above this value can show tip damage.
const double diagnosisHighNutrientThreshold = 92;

/// Temperature above this value can show upward leaf curling.
const double diagnosisHeatThresholdCelsius = 30;

/// Relative humidity below this value can show crispy leaf edges.
const double diagnosisDryAirThresholdPercent = 25;

/// Humidity required for visible mold-like symptom scoring.
const double diagnosisMoldHumidityThresholdPercent = 75;

/// Maximum air exchange for a visible mold-like symptom.
const double diagnosisMoldAirExchangeThreshold = 0.35;

/// Simulation lookback window retained in a plant death report.
const int deathReportLookbackSeconds = 604800;

/// Maximum number of recent timeline samples retained in a death report.
const int deathReportMaximumTimelinePoints = 14;

/// Maximum number of contributing factors shown in a death report.
const int deathReportMaximumFactors = 3;

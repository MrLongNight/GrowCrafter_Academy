/// Abstract equipment inputs for the tent climate simulation.
final class ClimateEquipmentProfile {
  /// Creates a validated equipment profile.
  const ClimateEquipmentProfile({
    required this.tentVolumeCubicMeters,
    required this.lampHeatLoad,
    required this.exhaustEffectiveness,
    required this.circulationEffectiveness,
    required this.filterResistance,
  });

  /// Relative tent size; must be positive.
  final double tentVolumeCubicMeters;

  /// Lamp heat load in normalized game units.
  final double lampHeatLoad;

  /// Exhaust effectiveness from 0 to 1.
  final double exhaustEffectiveness;

  /// Internal circulation effectiveness from 0 to 1.
  final double circulationEffectiveness;

  /// Filter airflow resistance from 0 to 1.
  final double filterResistance;

  /// Baseline equipment profile used before upgrades are installed.
  static const ClimateEquipmentProfile basic = ClimateEquipmentProfile(
    tentVolumeCubicMeters: 1.0,
    lampHeatLoad: 0.55,
    exhaustEffectiveness: 0.55,
    circulationEffectiveness: 0.35,
    filterResistance: 0.15,
  );
}

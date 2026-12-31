import 'package:growcrafter_academy/core/config/plant_config.dart';
import 'package:growcrafter_academy/core/state/json_value.dart';

/// Substrate presets supported by the MVP.
enum SubstrateType {
  /// Low initial nutrient reserve.
  light,

  /// Higher initial nutrient reserve.
  preFertilized,
}

/// Growing medium used by a plant.
enum GrowingMedium {
  /// Soil-based medium.
  soil,

  /// Soilless substrate such as coco or rockwool.
  soilless,

  /// Hydroponic root zone.
  hydro,
}

/// Growth phase persisted for one plant.
enum PlantStage {
  /// Seed has not germinated.
  seed,

  /// Germination has started.
  germination,

  /// Early seedling phase.
  seedling,

  /// Vegetative growth phase.
  vegetative,

  /// Transition before flowering.
  preflower,

  /// Flowering phase.
  flowering,

  /// Plant has reached maturity.
  ripe,
}

/// Immutable simulation state for one plant.
final class PlantState {
  /// Creates a validated plant snapshot.
  PlantState({
    required this.id,
    required this.strainId,
    required Map<String, Object?> phenotype,
    required this.stage,
    required this.ageSimSeconds,
    required this.size,
    required this.moisture,
    required this.nutrients,
    required this.health,
    required this.stress,
    required this.potSizeLiters,
    required Map<String, Object?> careStats,
    this.rootHealth = 100,
    this.substratePh = 6.5,
    this.substrateType = SubstrateType.light,
    this.growingMedium = GrowingMedium.soil,
    this.slotIndex,
    Map<String, Object?> additionalFields = const {},
  }) : phenotype = freezeJsonObject(phenotype),
       careStats = freezeJsonObject(careStats),
       additionalFields = freezeJsonObject(additionalFields) {
    if (id.isEmpty || strainId.isEmpty) {
      throw ArgumentError('Plant identifiers must not be empty.');
    }
    if (ageSimSeconds < 0 || !size.isFinite || size < 0) {
      throw ArgumentError(
        'Plant age and size must be finite and non-negative.',
      );
    }
    _validatePercent(moisture, 'moisture');
    _validatePercent(nutrients, 'nutrients');
    _validatePercent(health, 'health');
    _validatePercent(stress, 'stress');
    _validatePercent(rootHealth, 'rootHealth');
    final phMin = growingMedium == GrowingMedium.soil ? 6.0 : 5.5;
    final phMax = growingMedium == GrowingMedium.soil ? 7.0 : 6.2;
    if (!substratePh.isFinite || substratePh < phMin || substratePh > phMax) {
      throw ArgumentError.value(substratePh, 'substratePh');
    }
    if (slotIndex != null && (slotIndex! < 0 || slotIndex! >= plantSlotCount)) {
      throw ArgumentError.value(slotIndex, 'slotIndex');
    }
    if (!potSizeLiters.isFinite || potSizeLiters <= 0) {
      throw ArgumentError.value(potSizeLiters, 'potSizeLiters');
    }
  }

  /// Restores a plant from JSON.
  factory fromJson(Map<String, Object?> json) => PlantState(
    id: _readString(json['id'], 'plants.id'),
    strainId: _readString(json['strainId'], 'plants.strainId'),
    phenotype: readJsonObject(json['phenotype'], 'plants.phenotype'),
    stage: _readStage(json['stage']),
    ageSimSeconds: _readInt(json['ageSimSeconds'], 'plants.ageSimSeconds'),
    size: _readNumber(json['size'], 'plants.size'),
    moisture: _readNumber(json['moisture'], 'plants.moisture'),
    nutrients: _readNumber(json['nutrients'], 'plants.nutrients'),
    health: _readNumber(json['health'], 'plants.health'),
    stress: _readNumber(json['stress'], 'plants.stress'),
    potSizeLiters: _readNumber(json['potSizeLiters'], 'plants.potSizeLiters'),
    rootHealth: json['rootHealth'] == null
        ? 100
        : _readNumber(json['rootHealth'], 'plants.rootHealth'),
    substratePh: json['substratePh'] == null
        ? 6.5
        : _readNumber(json['substratePh'], 'plants.substratePh'),
    substrateType: _readSubstrateType(json['substrateType']),
    growingMedium: _readGrowingMedium(json['growingMedium']),
    slotIndex: json['slotIndex'] == null
        ? null
        : _readInt(json['slotIndex'], 'plants.slotIndex'),
    careStats: readJsonObject(json['careStats'], 'plants.careStats'),
    additionalFields: jsonAdditionalFields(json, const {
      'id',
      'strainId',
      'phenotype',
      'stage',
      'ageSimSeconds',
      'size',
      'moisture',
      'nutrients',
      'health',
      'stress',
      'potSizeLiters',
      'rootHealth',
      'substratePh',
      'substrateType',
      'growingMedium',
      'slotIndex',
      'careStats',
    }),
  );

  /// Stable save identifier.
  final String id;

  /// Identifier of the approved strain definition.
  final String strainId;

  /// Seed-specific phenotype values.
  final Map<String, Object?> phenotype;

  /// Current growth phase.
  final PlantStage stage;

  /// Age accumulated in simulation seconds.
  final int ageSimSeconds;

  /// Normalized plant size used by the simulation.
  final double size;

  /// Current moisture level from 0 to 100.
  final double moisture;

  /// Available nutrient level from 0 to 100.
  final double nutrients;

  /// Plant health from 0 to 100.
  final double health;

  /// Accumulated stress from 0 to 100.
  final double stress;

  /// Container volume in liters.
  final double potSizeLiters;

  /// Root system health from 0 to 100.
  final double rootHealth;

  /// Substrate pH placeholder on the 0 to 14 scale.
  final double substratePh;

  /// Substrate nutrient-reserve preset.
  final SubstrateType substrateType;

  /// Root-zone medium; older saves default to soil.
  final GrowingMedium growingMedium;

  /// Occupied room slot, null only for pre-slot legacy saves.
  final int? slotIndex;

  /// Time spent in care ranges, keyed by phase and metric.
  final Map<String, Object?> careStats;

  /// Unrecognized optional fields preserved for forward compatibility.
  final Map<String, Object?> additionalFields;

  /// Copies this plant while retaining all unchanged values.
  PlantState copyWith({
    String? id,
    String? strainId,
    Map<String, Object?>? phenotype,
    PlantStage? stage,
    int? ageSimSeconds,
    double? size,
    double? moisture,
    double? nutrients,
    double? health,
    double? stress,
    double? potSizeLiters,
    double? rootHealth,
    double? substratePh,
    SubstrateType? substrateType,
    GrowingMedium? growingMedium,
    int? slotIndex,
    bool clearSlotIndex = false,
    Map<String, Object?>? careStats,
    Map<String, Object?>? additionalFields,
  }) => PlantState(
    id: id ?? this.id,
    strainId: strainId ?? this.strainId,
    phenotype: phenotype ?? this.phenotype,
    stage: stage ?? this.stage,
    ageSimSeconds: ageSimSeconds ?? this.ageSimSeconds,
    size: size ?? this.size,
    moisture: moisture ?? this.moisture,
    nutrients: nutrients ?? this.nutrients,
    health: health ?? this.health,
    stress: stress ?? this.stress,
    potSizeLiters: potSizeLiters ?? this.potSizeLiters,
    rootHealth: rootHealth ?? this.rootHealth,
    substratePh: substratePh ?? this.substratePh,
    substrateType: substrateType ?? this.substrateType,
    growingMedium: growingMedium ?? this.growingMedium,
    slotIndex: clearSlotIndex ? null : slotIndex ?? this.slotIndex,
    careStats: careStats ?? this.careStats,
    additionalFields: additionalFields ?? this.additionalFields,
  );

  /// Serializes the plant to a fresh JSON object.
  Map<String, Object?> toJson() => <String, Object?>{
    ...copyJsonObject(additionalFields),
    'id': id,
    'strainId': strainId,
    'phenotype': copyJsonObject(phenotype),
    'stage': stage.name,
    'ageSimSeconds': ageSimSeconds,
    'size': size,
    'moisture': moisture,
    'nutrients': nutrients,
    'health': health,
    'stress': stress,
    'potSizeLiters': potSizeLiters,
    'rootHealth': rootHealth,
    'substratePh': substratePh,
    'substrateType': substrateType.name,
    'growingMedium': growingMedium.name,
    'slotIndex': slotIndex,
    'careStats': copyJsonObject(careStats),
  };
}

void _validatePercent(double value, String field) {
  if (!value.isFinite || value < 0 || value > 100) {
    throw ArgumentError.value(value, field, 'Must be between 0 and 100.');
  }
}

String _readString(Object? value, String field) {
  if (value is! String || value.isEmpty) {
    throw FormatException('Invalid $field value.');
  }
  return value;
}

int _readInt(Object? value, String field) {
  if (value is! int || value < 0) {
    throw FormatException('Invalid $field value.');
  }
  return value;
}

double _readNumber(Object? value, String field) {
  if (value is! num || !value.toDouble().isFinite) {
    throw FormatException('Invalid $field value.');
  }
  return value.toDouble();
}

GrowingMedium _readGrowingMedium(Object? value) {
  if (value == null) return GrowingMedium.soil;
  if (value is! String) {
    throw const FormatException('Invalid plants.growingMedium.');
  }
  return GrowingMedium.values.firstWhere(
    (medium) => medium.name == value,
    orElse: () => throw const FormatException('Unknown plants.growingMedium.'),
  );
}

PlantStage _readStage(Object? value) {
  if (value is! String) throw const FormatException('Invalid plants.stage.');
  return PlantStage.values.firstWhere(
    (stage) => stage.name == value,
    orElse: () => throw const FormatException('Unknown plants.stage value.'),
  );
}

SubstrateType _readSubstrateType(Object? value) {
  if (value == null) return SubstrateType.light;
  if (value is! String) {
    throw const FormatException('Invalid plants.substrateType.');
  }
  return SubstrateType.values.firstWhere(
    (type) => type.name == value,
    orElse: () => throw const FormatException('Unknown plants.substrateType.'),
  );
}

import 'package:growcrafter_academy/core/state/json_value.dart';

/// One installed equipment item before feature-specific values are introduced.
final class EquipmentItemState {
  /// Creates a validated equipment item.
  EquipmentItemState({
    required this.id,
    required this.type,
    required this.tier,
    Map<String, Object?> attributes = const {},
    Map<String, Object?> additionalFields = const {},
  }) : attributes = freezeJsonObject(attributes),
       additionalFields = freezeJsonObject(additionalFields) {
    if (id.isEmpty || type.isEmpty || tier.isEmpty) {
      throw ArgumentError('Equipment identifiers and tier must not be empty.');
    }
  }

  /// Restores an equipment item from JSON.
  factory fromJson(Map<String, Object?> json) {
    final id = json['id'];
    final type = json['type'];
    final tier = json['tier'];
    if (id is! String ||
        id.isEmpty ||
        type is! String ||
        type.isEmpty ||
        tier is! String ||
        tier.isEmpty) {
      throw const FormatException('Invalid equipment identity or tier.');
    }
    return EquipmentItemState(
      id: id,
      type: type,
      tier: tier,
      attributes: readJsonObject(
        json['attributes'] ?? <String, Object?>{},
        'equipment.attributes',
      ),
      additionalFields: jsonAdditionalFields(json, const {
        'id',
        'type',
        'tier',
        'attributes',
      }),
    );
  }

  /// Stable inventory identifier.
  final String id;

  /// Equipment kind, such as an LED lamp or exhaust fan.
  final String type;

  /// Quality tier.
  final String tier;

  /// Feature-specific values added by later simulation tasks.
  final Map<String, Object?> attributes;

  /// Unrecognized optional fields.
  final Map<String, Object?> additionalFields;

  /// Serializes the item.
  Map<String, Object?> toJson() => <String, Object?>{
    ...copyJsonObject(additionalFields),
    'id': id,
    'type': type,
    'tier': tier,
    'attributes': copyJsonObject(attributes),
  };
}

/// Immutable collection of installed equipment, keyed by item identifier.
final class EquipmentSetup {
  /// Creates an equipment setup.
  EquipmentSetup({Map<String, EquipmentItemState> items = const {}})
    : items = Map<String, EquipmentItemState>.unmodifiable(items) {
    for (final entry in items.entries) {
      if (entry.key != entry.value.id) {
        throw ArgumentError('Equipment map keys must match item identifiers.');
      }
    }
  }

  /// Restores an equipment setup from its JSON object.
  factory fromJson(Map<String, Object?> json) {
    final items = <String, EquipmentItemState>{};
    for (final entry in json.entries) {
      final item = EquipmentItemState.fromJson(
        readJsonObject(entry.value, 'room.equipment.${entry.key}'),
      );
      if (entry.key != item.id) {
        throw FormatException(
          'Equipment key ${entry.key} does not match item id ${item.id}.',
        );
      }
      items[entry.key] = item;
    }
    return EquipmentSetup(items: items);
  }

  /// Installed items keyed by stable item identifier.
  final Map<String, EquipmentItemState> items;

  /// Returns a copy with the supplied equipment map.
  EquipmentSetup copyWith({Map<String, EquipmentItemState>? items}) =>
      EquipmentSetup(items: items ?? this.items);

  /// Serializes installed equipment.
  Map<String, Object?> toJson() => <String, Object?>{
    for (final entry in items.entries) entry.key: entry.value.toJson(),
  };
}

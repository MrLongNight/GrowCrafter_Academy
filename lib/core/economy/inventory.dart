import 'package:growcrafter_academy/core/state/json_value.dart';

/// Immutable stack of purchased virtual shop goods.
final class InventoryEntry {
  /// Creates a validated inventory entry.
  InventoryEntry({
    required this.itemId,
    required this.quantity,
    this.remainingUnits,
  }) {
    if (!_isId(itemId)) throw ArgumentError.value(itemId, 'itemId');
    if (quantity < 1) throw ArgumentError.value(quantity, 'quantity');
    if (remainingUnits != null &&
        (!remainingUnits!.isFinite || remainingUnits! < 0)) {
      throw ArgumentError.value(remainingUnits, 'remainingUnits');
    }
  }

  /// Restores an entry from save JSON.
  factory InventoryEntry.fromJson(Map<String, Object?> json) {
    final id = json['itemId'];
    final count = json['quantity'];
    final units = json['remainingUnits'];
    if (id is! String ||
        !_isId(id) ||
        count is! int ||
        count < 1 ||
        (units != null && units is! num) ||
        (units is num && (!units.isFinite || units < 0))) {
      throw const FormatException('Invalid inventory entry.');
    }
    return InventoryEntry(
      itemId: id,
      quantity: count,
      remainingUnits: (units as num?)?.toDouble(),
    );
  }

  /// Stable catalogue item identifier.
  final String itemId;

  /// Number of purchased packages or discrete items.
  final int quantity;

  /// Remaining measured material units, when defined by the catalogue.
  final double? remainingUnits;

  /// Serializes this entry.
  Map<String, Object?> toJson() => {
    'itemId': itemId,
    'quantity': quantity,
    if (remainingUnits != null) 'remainingUnits': remainingUnits,
  };
}

bool _isId(String value) => RegExp(r'^[a-z][a-z0-9_]*$').hasMatch(value);

/// Parses and validates a persisted inventory list.
List<InventoryEntry> parseInventory(List<Object?> source) =>
    List<InventoryEntry>.unmodifiable(
      source.map((raw) {
        if (raw is! Map)
          throw const FormatException('Invalid inventory entry.');
        return InventoryEntry.fromJson(readJsonObject(raw, 'inventory entry'));
      }),
    );
Formatted 1 file (1 changed) in 0.00 seconds.

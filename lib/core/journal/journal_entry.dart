import 'package:growcrafter_academy/core/state/json_value.dart';

/// Kind of non-chart journal entry.
enum JournalEntryKind {
  /// Simulation or system event.
  event,

  /// Player-initiated action.
  action,

  /// Reference to a phase image stored elsewhere.
  phaseImage,
}

/// Immutable event, action or image reference in a grow journal.
final class JournalEntry {
  /// Creates a validated journal entry.
  factory JournalEntry({
    required int timeSeconds,
    required JournalEntryKind kind,
    required String id,
    Map<String, Object?> data = const {},
  }) {
    if (timeSeconds < 0 || id.trim().isEmpty) {
      throw ArgumentError('Invalid journal entry.');
    }
    return JournalEntry._(
      timeSeconds: timeSeconds,
      kind: kind,
      id: id,
      data: freezeJsonObject(data),
    );
  }

  /// Restores a validated journal entry.
  factory JournalEntry.fromJson(Map<String, Object?> json) {
    final rawKind = json['kind'];
    if (rawKind is! String) {
      throw const FormatException('Invalid journal kind.');
    }
    final kind = JournalEntryKind.values.where(
      (value) => value.name == rawKind,
    );
    if (kind.isEmpty) throw const FormatException('Unknown journal kind.');
    return JournalEntry(
      timeSeconds: _readInt(json, 'timeSeconds'),
      kind: kind.first,
      id: json['id'] is String ? json['id']! as String : '',
      data: readJsonObject(json['data'], 'journal entry data'),
    );
  }

  const JournalEntry._({
    required this.timeSeconds,
    required this.kind,
    required this.id,
    required this.data,
  });

  /// Simulation timestamp.
  final int timeSeconds;

  /// Entry category.
  final JournalEntryKind kind;

  /// Stable event, action or image identifier.
  final String id;

  /// JSON-compatible parameters or phase metadata.
  final Map<String, Object?> data;

  /// Serializes this journal entry.
  Map<String, Object?> toJson() => {
    'timeSeconds': timeSeconds,
    'kind': kind.name,
    'id': id,
    'data': copyJsonObject(data),
  };


}

int _readInt(Map<String, Object?> json, String key) {
  final value = json[key];
  if (value is! int) throw FormatException('Invalid journal field: $key.');
  return value;
}

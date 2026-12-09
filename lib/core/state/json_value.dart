/// Validates and copies JSON object values used by persisted state models.
Map<String, Object?> readJsonObject(Object? value, String field) {
  if (value is! Map) {
    throw FormatException('Missing or invalid $field object.');
  }
  final result = <String, Object?>{};
  for (final entry in value.entries) {
    if (entry.key is! String) {
      throw FormatException('Invalid key in $field object.');
    }
    result[entry.key as String] = entry.value;
  }
  return result;
}

/// Returns a deeply immutable JSON object.
Map<String, Object?> freezeJsonObject(Map<String, Object?> value) =>
    Map<String, Object?>.unmodifiable({
      for (final entry in value.entries)
        entry.key: freezeJsonValue(entry.value),
    });

/// Reads and deeply freezes a JSON array.
List<Object?> readJsonArray(Object? value, String field) {
  if (value is! List) {
    throw FormatException('Missing or invalid $field array.');
  }
  return List<Object?>.unmodifiable(value.map(freezeJsonValue));
}

/// Reads a JSON array whose entries must all be strings.
List<String> readJsonStringArray(Object? value, String field) {
  if (value is! List || value.any((entry) => entry is! String)) {
    throw FormatException('Missing or invalid $field string array.');
  }
  return List<String>.unmodifiable(value.cast<String>());
}

/// Recursively freezes one JSON-compatible value.
Object? freezeJsonValue(Object? value) {
  if (value is Map) {
    final copy = <String, Object?>{};
    for (final entry in value.entries) {
      if (entry.key is! String) {
        throw const FormatException('JSON object keys must be strings.');
      }
      copy[entry.key as String] = freezeJsonValue(entry.value);
    }
    return Map<String, Object?>.unmodifiable(copy);
  }
  if (value is List) {
    return List<Object?>.unmodifiable(value.map(freezeJsonValue));
  }
  if (value == null || value is String || value is bool || value is int) {
    return value;
  }
  if (value is double && value.isFinite) {
    return value;
  }
  throw const FormatException('Save contains a non-JSON value.');
}

/// Copies a JSON object into fresh mutable collections.
Map<String, Object?> copyJsonObject(Map<String, Object?> value) =>
    <String, Object?>{
      for (final entry in value.entries)
        entry.key: copyJsonValue(entry.value),
    };

/// Copies a JSON array into a fresh mutable list.
List<Object?> copyJsonArray(List<Object?> value) =>
    value.map(copyJsonValue).toList();

/// Copies one nested JSON value into fresh mutable collections.
Object? copyJsonValue(Object? value) {
  if (value is Map) {
    final result = <String, Object?>{};
    for (final entry in value.entries) {
      if (entry.key is! String) {
        throw const FormatException('JSON object keys must be strings.');
      }
      result[entry.key as String] = copyJsonValue(entry.value);
    }
    return result;
  }
  if (value is List) {
    return value.map(copyJsonValue).toList();
  }
  return value;
}

/// Extracts unrecognized fields so forward-compatible metadata is preserved.
Map<String, Object?> jsonAdditionalFields(
  Map<String, Object?> json,
  Set<String> knownFields,
) => <String, Object?>{
  for (final entry in json.entries)
    if (!knownFields.contains(entry.key)) entry.key: entry.value,
};

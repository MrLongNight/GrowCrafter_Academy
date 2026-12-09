// Catalog factories are grouped with their validation and lookup methods.
// ignore_for_file: sort_constructors_first

import 'dart:convert';

import 'package:growcrafter_academy/core/sim/genetics/strain_def.dart';

/// Validated, release-safe strain catalog.
final class StrainCatalog {
  /// Creates a catalog from already validated definitions.
  StrainCatalog(Iterable<StrainDef> strains)
    : strains = List<StrainDef>.unmodifiable(strains) {
    final ids = <String>{};
    for (final strain in this.strains) {
      if (!ids.add(strain.id)) {
        throw ArgumentError('Duplicate strain id: ${strain.id}');
      }
    }
  }

  /// Maximum number of varieties available in the MVP.
  static const int mvpLimit = 6;

  /// All catalog records, including non-release records.
  final List<StrainDef> strains;

  /// Parses the catalog JSON and enforces the MVP release rules.
  factory StrainCatalog.fromJsonString(String source) {
    final decoded = jsonDecode(source);
    if (decoded is! Map ||
        decoded['schemaVersion'] != 1 ||
        decoded['strains'] is! List) {
      throw const FormatException(
        'Invalid strain catalog root or schema version.',
      );
    }
    final parsed = (decoded['strains'] as List)
        .map((entry) {
          if (entry is! Map) {
            throw const FormatException('Invalid strain catalog entry.');
          }
          return StrainDef.fromJson(Map<String, Object?>.from(entry));
        })
        .toList(growable: false);
    return StrainCatalog(parsed);
  }

  /// Only approved fictional MVP varieties are selectable by players.
  List<StrainDef> get availableForMvp {
    final approved = strains
        .where(
          (strain) =>
              strain.status == StrainReviewStatus.approved &&
              strain.type != StrainType.regular,
        )
        .toList(growable: false);
    if (approved.length > mvpLimit) {
      throw StateError(
        'MVP strain catalog exceeds $mvpLimit approved entries.',
      );
    }
    return List<StrainDef>.unmodifiable(approved);
  }

  /// Returns a playable approved strain or rejects the catalog entry.
  StrainDef selectableById(String id) {
    final strain = byId(id);
    if (strain == null ||
        strain.status != StrainReviewStatus.approved ||
        strain.type == StrainType.regular) {
      throw StateError('Strain is not approved for MVP selection: $id');
    }
    return strain;
  }

  /// Looks up a strain by stable identifier.
  StrainDef? byId(String id) {
    for (final strain in strains) {
      if (strain.id == id) return strain;
    }
    return null;
  }
}

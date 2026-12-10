import 'dart:convert';

import 'package:growcrafter_academy/core/config/journal_config.dart';
import 'package:growcrafter_academy/core/journal/journal_entry.dart';
import 'package:growcrafter_academy/core/journal/journal_sample.dart';
import 'package:growcrafter_academy/core/state/json_value.dart';

export 'package:growcrafter_academy/core/journal/journal_entry.dart';
export 'package:growcrafter_academy/core/journal/journal_sample.dart';

/// Immutable, bounded journal for one grow.
final class GrowJournal {
  /// Creates an empty journal for [growId].
  factory GrowJournal({required String growId}) {
    if (growId.trim().isEmpty) throw ArgumentError.value(growId, 'growId');
    return GrowJournal._(
      growId: growId,
      samples: const [],
      entries: const [],
    );
  }

  const GrowJournal._({
    required this.growId,
    required this.samples,
    required this.entries,
  });

  /// Stable grow identifier.
  final String growId;
  /// Ordered chart samples, limited to two per simulation day.
  final List<JournalSample> samples;
  /// Ordered event, action and phase-image entries.
  final List<JournalEntry> entries;

  /// Appends a sample; after two daily samples, replaces that day's latest.
  GrowJournal appendSample(JournalSample sample) {
    if (samples.isNotEmpty && sample.timeSeconds < samples.last.timeSeconds) {
      throw ArgumentError('Journal samples must be chronological.');
    }
    final day = sample.timeSeconds ~/ 86400;
    final dayIndexes = [
      for (var index = 0; index < samples.length; index++)
        if (samples[index].timeSeconds ~/ 86400 == day) index,
    ];
    final updated = [...samples];
    if (dayIndexes.length < journalMaximumSamplesPerDay) {
      updated.add(sample);
    } else {
      updated[dayIndexes.last] = sample;
    }
    return GrowJournal._(
      growId: growId,
      samples: List.unmodifiable(updated),
      entries: entries,
    );
  }

  /// Records a simulation or system event.
  GrowJournal recordEvent({
    required int timeSeconds,
    required String eventId,
    Map<String, Object?> parameters = const {},
  }) => _appendEntry(
    JournalEntry(
      timeSeconds: timeSeconds,
      kind: JournalEntryKind.event,
      id: eventId,
      data: parameters,
    ),
  );

  /// Records a player action.
  GrowJournal recordAction({
    required int timeSeconds,
    required String actionId,
    Map<String, Object?> parameters = const {},
  }) => _appendEntry(
    JournalEntry(
      timeSeconds: timeSeconds,
      kind: JournalEntryKind.action,
      id: actionId,
      data: parameters,
    ),
  );

  /// Adds a reference to a phase image stored outside the save journal.
  GrowJournal addPhaseImage({
    required int timeSeconds,
    required String imageId,
    required String phaseId,
  }) {
    if (entries.any(
      (entry) => entry.kind == JournalEntryKind.phaseImage && entry.id == imageId,
    )) {
      throw ArgumentError.value(imageId, 'imageId', 'Duplicate phase image.');
    }
    return _appendEntry(
      JournalEntry(
        timeSeconds: timeSeconds,
        kind: JournalEntryKind.phaseImage,
        id: imageId,
        data: {'phaseId': phaseId},
      ),
    );
  }

  GrowJournal _appendEntry(JournalEntry entry) {
    final updated = [...entries, entry]
      ..sort((left, right) => left.timeSeconds.compareTo(right.timeSeconds));
    return GrowJournal._(
      growId: growId,
      samples: samples,
      entries: List.unmodifiable(updated),
    );
  }

  /// Approximate serialized JSON size in UTF-8 bytes.
  int get storageBytes => utf8.encode(jsonEncode(toJson())).length;

  /// Whether this journal remains within its configured per-grow budget.
  bool get isWithinStorageBudget => storageBytes <= journalStorageBudgetBytes;

  /// Serializes the complete journal.
  Map<String, Object?> toJson() => {
    'growId': growId,
    'samples': samples.map((sample) => sample.toJson()).toList(),
    'entries': entries.map((entry) => entry.toJson()).toList(),
  };

  /// Restores a journal and validates its daily sampling limits.
  factory GrowJournal.fromJson(Map<String, Object?> json) {
    final growId = json['growId'];
    if (growId is! String || growId.trim().isEmpty) {
      throw const FormatException('Invalid journal grow ID.');
    }
    final samples = _readRecordList(json['samples'], 'samples')
        .map(JournalSample.fromJson)
        .toList();
    final entries = _readRecordList(json['entries'], 'entries')
        .map(JournalEntry.fromJson)
        .toList();
    _validateSamples(samples);
    return GrowJournal._(
      growId: growId,
      samples: List.unmodifiable(samples),
      entries: List.unmodifiable(entries),
    );
  }

  static void _validateSamples(List<JournalSample> samples) {
    var previousTime = -1;
    final samplesPerDay = <int, int>{};
    for (final sample in samples) {
      if (sample.timeSeconds < previousTime) {
        throw const FormatException('Journal samples are not chronological.');
      }
      previousTime = sample.timeSeconds;
      final day = sample.timeSeconds ~/ 86400;
      final count = (samplesPerDay[day] ?? 0) + 1;
      if (count > journalMaximumSamplesPerDay) {
        throw const FormatException('Journal exceeds its daily sample limit.');
      }
      samplesPerDay[day] = count;
    }
  }
}

List<Map<String, Object?>> _readRecordList(Object? value, String field) {
  if (value is! List) throw FormatException('Invalid journal $field.');
  return value.map((entry) => readJsonObject(entry, '$field[]')).toList();
}

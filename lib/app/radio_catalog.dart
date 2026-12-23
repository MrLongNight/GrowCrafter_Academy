/// Radio station profiles and deterministic no-repeat track rotation.
///
/// The catalogue intentionally contains no bundled tracks yet. A track only
/// enters a station playlist after its audio asset has passed technical QA,
/// licensing review and the project's required listening approval.
final class RadioTrack {
  const RadioTrack({
    required this.id,
    required this.assetPath,
    required this.title,
    required this.artistDisplay,
    required this.duration,
    this.bpm,
  });

  final String id;
  final String assetPath;
  final String title;
  final String artistDisplay;
  final Duration duration;
  final int? bpm;
}

/// A curated radio station identity and its approved track candidates.
final class RadioStation {
  const RadioStation({
    required this.id,
    required this.name,
    required this.genre,
    required this.description,
    required this.minBpm,
    required this.maxBpm,
    this.tracks = const <RadioTrack>[],
  }) : assert(minBpm > 0),
       assert(maxBpm >= minBpm);

  final String id;
  final String name;
  final String genre;
  final String description;
  final int minBpm;
  final int maxBpm;
  final List<RadioTrack> tracks;
}

/// The canonical station identities for the first radio release.
///
/// Empty playlists are deliberate: QA-only or unreviewed tracks must never
/// become playable merely because a filename resembles a station.
abstract final class RadioCatalog {
  static const stations = <RadioStation>[
    RadioStation(
      id: 'deep_house',
      name: 'Blue Hour FM',
      genre: 'Deep House / Organic House',
      description: 'Warm basslines, soft percussion and evolving sunset pads.',
      minBpm: 100,
      maxBpm: 116,
    ),
    RadioStation(
      id: 'dub_techno',
      name: 'Dub Garden Radio',
      genre: 'Dub Techno',
      description:
          'Hypnotic chords, spacious echoes and deep, restrained grooves.',
      minBpm: 95,
      maxBpm: 112,
    ),
    RadioStation(
      id: 'night_electronica',
      name: 'Night Shift',
      genre: 'Electronic / Melodic / Leftfield',
      description:
          'Atmospheric synthesizers, melodic textures and reduced beats.',
      minBpm: 80,
      maxBpm: 108,
    ),
    RadioStation(
      id: 'jazz_lounge',
      name: 'Velvet Jazz',
      genre: 'Late Night Jazz / Nu Jazz',
      description: 'Rhodes, upright bass, brushed drums and understated horns.',
      minBpm: 80,
      maxBpm: 110,
    ),
    RadioStation(
      id: 'afterglow',
      name: 'Afterglow FM',
      genre: 'Downtempo / Trip-Hop / Ambient Electronica',
      description:
          'Slow breakbeats, hazy textures and cinematic late-night moods.',
      minBpm: 70,
      maxBpm: 105,
    ),
  ];

  static RadioStation? stationById(String id) {
    for (final station in stations) {
      if (station.id == id) return station;
    }
    return null;
  }
}

/// Selects playlist tracks without repeating recent titles.
///
/// [randomIndex] is supplied by the caller so selection can use a seeded
/// random source in gameplay and remain deterministic in unit tests.
final class RadioRotation {
  RadioRotation({required List<RadioTrack> tracks, int historyLimit = 3})
    : _tracks = List<RadioTrack>.unmodifiable(_uniqueTracks(tracks)),
      _historyLimit = historyLimit {
    if (historyLimit < 1) {
      throw ArgumentError.value(historyLimit, 'historyLimit', 'must be >= 1');
    }
  }

  final List<RadioTrack> _tracks;
  final int _historyLimit;
  final List<String> _history = <String>[];

  List<String> get recentTrackIds => List<String>.unmodifiable(_history);

  RadioTrack? nextTrack({required int randomIndex}) {
    if (_tracks.isEmpty) return null;

    var candidates = _tracks
        .where((track) => !_history.contains(track.id))
        .toList(growable: false);

    // Small playlists cannot satisfy a three-track exclusion window forever.
    // In that case, prevent an immediate repeat before relaxing the history.
    if (candidates.isEmpty) {
      final currentId = _history.isEmpty ? null : _history.last;
      candidates = _tracks
          .where((track) => track.id != currentId)
          .toList(growable: false);
    }
    if (candidates.isEmpty) candidates = _tracks;

    final index = randomIndex.abs() % candidates.length;
    final selected = candidates[index];
    _history
      ..remove(selected.id)
      ..add(selected.id);
    while (_history.length > _historyLimit) {
      _history.removeAt(0);
    }
    return selected;
  }

  static List<RadioTrack> _uniqueTracks(List<RadioTrack> tracks) {
    final seen = <String>{};
    return tracks.where((track) => seen.add(track.id)).toList(growable: false);
  }
}

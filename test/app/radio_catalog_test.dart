import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/app/radio_catalog.dart';

RadioTrack _track(String id) => RadioTrack(
  id: id,
  assetPath: 'game_assets/runtime/audio/music/$id.ogg',
  title: id,
  artistDisplay: 'GrowCrafter Original',
  duration: const Duration(minutes: 4),
);

void main() {
  group('RadioCatalog', () {
    test('defines the five distinct station profiles without fake tracks', () {
      expect(RadioCatalog.stations, hasLength(5));
      expect(
        RadioCatalog.stations.map((station) => station.id).toSet(),
        hasLength(5),
      );
      expect(RadioCatalog.stationById('deep_house')?.name, 'Blue Hour FM');
      expect(RadioCatalog.stationById('dub_techno')?.name, 'Dub Garden Radio');
      expect(
        RadioCatalog.stationById('night_electronica')?.genre,
        contains('Melodic'),
      );
      expect(
        RadioCatalog.stationById('jazz_lounge')?.genre,
        contains('Jazz'),
      );
      expect(
        RadioCatalog.stationById('afterglow')?.genre,
        contains('Trip-Hop'),
      );
      expect(
        RadioCatalog.stations.every((station) => station.tracks.isEmpty),
        isTrue,
      );
      expect(RadioCatalog.stationById('unknown'), isNull);
    });
  });

  group('RadioRotation', () {
    test('returns null for an empty playlist', () {
      final rotation = RadioRotation(tracks: <RadioTrack>[]);
      expect(rotation.nextTrack(randomIndex: 0), isNull);
    });

    test('deduplicates IDs and avoids the last three tracks', () {
      final rotation = RadioRotation(
        tracks: <RadioTrack>[
          _track('a'),
          _track('b'),
          _track('c'),
          _track('d'),
          _track('a'),
        ],
      );

      final played = <String>[
        for (var i = 0; i < 4; i++) rotation.nextTrack(randomIndex: 0)!.id,
      ];

      expect(played.toSet(), hasLength(4));
      expect(played, <String>['a', 'b', 'c', 'd']);
      expect(rotation.recentTrackIds, <String>['b', 'c', 'd']);
    });

    test('small playlists do not repeat the current track when possible', () {
      final rotation = RadioRotation(
        tracks: <RadioTrack>[_track('a'), _track('b')],
      );
      final first = rotation.nextTrack(randomIndex: 0);
      final second = rotation.nextTrack(randomIndex: 0);
      expect(first?.id, 'a');
      expect(second?.id, 'b');
    });

    test('rejects a zero or negative history window', () {
      expect(
        () => RadioRotation(tracks: <RadioTrack>[], historyLimit: 0),
        throwsArgumentError,
      );
    });
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/core/journal/grow_journal.dart';

void main() {
  JournalSample sample(int seconds, double stress) => JournalSample(
    timeSeconds: seconds,
    moisturePercent: 55,
    temperatureCelsius: 22,
    humidityPercent: 50,
    stressPercent: stress,
  );

  group('GrowJournal', () {
    test('retains at most two samples per simulation day', () {
      final journal = GrowJournal(growId: 'grow_1')
          .appendSample(sample(100, 10))
          .appendSample(sample(200, 20))
          .appendSample(sample(300, 30))
          .appendSample(sample(86400 + 100, 40));

      expect(journal.samples, hasLength(3));
      expect(journal.samples[0].timeSeconds, 100);
      expect(journal.samples[1].timeSeconds, 300);
      expect(journal.samples[2].timeSeconds, 86500);
    });

    test('records events, player actions and phase image references', () {
      final journal = GrowJournal(growId: 'grow_1')
          .recordEvent(
            timeSeconds: 100,
            eventId: 'plant_stage_changed',
            parameters: {'stage': 'flowering'},
          )
          .recordAction(timeSeconds: 200, actionId: 'water_plant')
          .addPhaseImage(
            timeSeconds: 300,
            imageId: 'phase_image_1',
            phaseId: 'flowering',
          );

      expect(journal.entries, hasLength(3));
      expect(journal.entries.map((entry) => entry.kind), [
        JournalEntryKind.event,
        JournalEntryKind.action,
        JournalEntryKind.phaseImage,
      ]);
    });

    test('round-trips through JSON and preserves nested parameters', () {
      final journal = GrowJournal(growId: 'grow_1')
          .appendSample(sample(100, 12))
          .recordAction(
            timeSeconds: 200,
            actionId: 'adjust_climate',
            parameters: {
              'target': {'humidity': 55},
            },
          );
      final restored = GrowJournal.fromJson(journal.toJson());

      expect(restored.toJson(), journal.toJson());
      expect(restored.storageBytes, journal.storageBytes);
    });

    test('keeps a 200-day sample history below the 200 KB budget', () {
      var journal = GrowJournal(growId: 'grow_long');
      for (var day = 0; day < 200; day++) {
        journal = journal
            .appendSample(sample(day * 86400, 10))
            .appendSample(sample(day * 86400 + 43200, 20));
      }

      expect(journal.samples, hasLength(400));
      expect(journal.isWithinStorageBudget, isTrue);
      expect(journal.storageBytes, lessThan(200 * 1024));
    });

    test('rejects non-chronological samples and duplicate phase images', () {
      final journal = GrowJournal(growId: 'grow_1')
          .appendSample(sample(200, 10));
      expect(() => journal.appendSample(sample(100, 10)), throwsArgumentError);
      final withImage = journal.addPhaseImage(
        timeSeconds: 300,
        imageId: 'image_1',
        phaseId: 'seedling',
      );
      expect(
        () => withImage.addPhaseImage(
          timeSeconds: 400,
          imageId: 'image_1',
          phaseId: 'flowering',
        ),
        throwsArgumentError,
      );
    });
  });
}

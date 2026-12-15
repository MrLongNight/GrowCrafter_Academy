import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/core/random/seeded_rng.dart';
import 'package:growcrafter_academy/core/state/game_state.dart';
import 'package:growcrafter_academy/core/state/game_state_models.dart';
import 'package:growcrafter_academy/core/time/time_controller.dart';

void main() {
  group('GameSettings', () {
    test('round-trips supported values and preserves unknown fields', () {
      final settings = GameSettings.fromJson({
        'language': 'en',
        'examsEnabled': false,
        'reminderIntervalHours': 12,
        'futurePreference': {'enabled': true},
      });

      expect(settings.language, 'en');
      expect(settings.examsEnabled, isFalse);
      expect(settings.reminderIntervalHours, 12);
      expect(settings.toJson()['futurePreference'], {'enabled': true});
      final nested = settings.additionalFields['futurePreference']! as Map;
      expect(() => nested['enabled'] = false, throwsUnsupportedError);
    });

    test('copyWith updates settings and clears the optional reminder', () {
      final settings = GameSettings(
        language: 'de',
        examsEnabled: true,
        reminderIntervalHours: 8,
      );
      final changed = settings.copyWith(
        language: 'en',
        clearReminderIntervalHours: true,
      );

      expect(changed.language, 'en');
      expect(changed.examsEnabled, isTrue);
      expect(changed.reminderIntervalHours, isNull);
    });

    test('persists only age confirmation and legal notice timestamps', () {
      final settings = GameSettings.fromJson({
        'language': 'de',
        'examsEnabled': true,
        'reminderIntervalHours': null,
        'ageConfirmedAtUtc': '2026-12-15T08:00:00Z',
        'legalNoticeAcceptedAtUtc': '2026-12-15T08:01:00Z',
      });

      expect(settings.ageConfirmedAtUtc, DateTime.utc(2026, 12, 15, 8));
      expect(
        settings.legalNoticeAcceptedAtUtc,
        DateTime.utc(2026, 12, 15, 8, 1),
      );
      expect(settings.toJson()['ageConfirmedAtUtc'], '2026-12-15T08:00:00.000Z');
      expect(
        settings.copyWith(clearAgeConfirmedAtUtc: true).ageConfirmedAtUtc,
        isNull,
      );
      expect(
        settings
            .copyWith(clearLegalNoticeAcceptedAtUtc: true)
            .legalNoticeAcceptedAtUtc,
        isNull,
      );
      expect(
        settings.toJson().containsKey('dateOfBirth'),
        isFalse,
      );
    });

    test('rejects malformed age confirmation timestamps', () {
      expect(
        () => GameSettings.fromJson({
          'language': 'de',
          'examsEnabled': true,
          'reminderIntervalHours': null,
          'ageConfirmedAtUtc': 'not-a-date',
        }),
        throwsFormatException,
      );
    });

    test('rejects unknown languages and invalid reminder intervals', () {
      expect(
        () => GameSettings.fromJson({
          'language': 'fr',
          'examsEnabled': true,
          'reminderIntervalHours': null,
        }),
        throwsFormatException,
      );
      expect(
        () => GameSettings.fromJson({
          'language': 'de',
          'examsEnabled': true,
          'reminderIntervalHours': 0,
        }),
        throwsFormatException,
      );
    });
  });

  group('Wallet', () {
    test('round-trips coins and preserves extra metadata', () {
      final wallet = Wallet.fromJson({'coins': 125, 'ledgerVersion': 2});

      expect(wallet.coins, 125);
      expect(wallet.toJson(), {
        'ledgerVersion': 2,
        'coins': 125,
        'ledger': <Object?>[],
      });
      expect(wallet.copyWith(coins: 75).coins, 75);
    });

    test('rejects negative and non-integer balances', () {
      expect(() => Wallet.fromJson({'coins': -1}), throwsFormatException);
      expect(() => Wallet.fromJson({'coins': 2.5}), throwsFormatException);
      expect(() => Wallet(coins: -1), throwsArgumentError);
    });
  });

  group('TimeState', () {
    test('round-trips a boost and allows clearing it with copyWith', () {
      final start = DateTime.utc(2026, 12, 9);
      final boost = BoostState(
        factor: SpeedFactor.x3,
        startsAtUtc: start,
        endsAtUtc: start.add(const Duration(hours: 8)),
      );
      final time = TimeState(
        permanentFactor: SpeedFactor.x1,
        activeBoost: boost,
      );
      final restored = TimeState.fromJson(time.toJson());

      expect(restored.activeBoost?.factor, SpeedFactor.x3);
      expect(restored.activeBoost?.startsAtUtc, start);
      expect(restored.copyWith(clearActiveBoost: true).activeBoost, isNull);
    });
  });

  group('PlayerState', () {
    test('round-trips appearance and selected job', () {
      final player = PlayerState.fromJson({
        'appearance': {'hair': 'short'},
        'jobId': 'warehouse',
        'futureField': 'preserved',
      });

      expect(player.jobId, 'warehouse');
      expect(player.appearance['hair'], 'short');
      expect(player.toJson()['futureField'], 'preserved');
      expect(player.copyWith(clearJobId: true).jobId, isNull);
    });

    test('rejects non-string job identifiers', () {
      expect(
        () => PlayerState.fromJson({
          'appearance': <String, Object?>{},
          'jobId': 4,
        }),
        throwsFormatException,
      );
    });
  });

  group('UnlockState', () {
    test('round-trips course progress and category unlocks', () {
      final unlocks = UnlockState.fromJson({
        'courseProgress': {
          'indoor_basics': {'completedParts': 2},
        },
        'categories': ['seeds', 'equipment'],
      });

      expect(unlocks.categories, ['seeds', 'equipment']);
      expect(unlocks.courseProgress['indoor_basics'], {'completedParts': 2});
      expect(unlocks.copyWith(categories: ['equipment']).categories, [
        'equipment',
      ]);
    });

    test('rejects categories that are not string identifiers', () {
      expect(
        () => UnlockState.fromJson({
          'courseProgress': <String, Object?>{},
          'categories': ['seeds', 4],
        }),
        throwsFormatException,
      );
    });
  });

  group('RoomState', () {
    test('round-trips equipment and preserves the three-slot maximum', () {
      final room = RoomState.fromJson({
        'plantSlots': 3,
        'tent': null,
        'equipment': {
          'lamp': {
            'id': 'lamp',
            'type': 'ledLamp',
            'tier': 'basic',
            'attributes': {'enabled': true},
          },
        },
        'environment': {
          'temperatureCelsius': 22.0,
          'relativeHumidityPercent': 55.0,
        },
      });

      expect(room.plantSlots, 3);
      expect(room.equipment.items['lamp']?.attributes['enabled'], true);
      expect(room.copyWith(plantSlots: 2).plantSlots, 2);
    });

    test('rejects a plant-slot count outside the MVP limit', () {
      expect(
        () => RoomState.fromJson({
          'plantSlots': 4,
          'tent': null,
          'equipment': <String, Object?>{},
        }),
        throwsFormatException,
      );
    });
  });

  test(
    'GameState exposes typed domains and copies without JSON round-trips',
    () {
      final original = GameState.initial(
        nowUtc: DateTime.utc(2026, 12, 9),
        rng: SeededRng(42),
      );
      final changed = original.copyWith(
        wallet: original.wallet.copyWith(coins: 725),
        settings: original.settings.copyWith(language: 'en'),
        room: original.room.copyWith(plantSlots: 2),
      );

      expect(changed.settings, isA<GameSettings>());
      expect(changed.wallet, isA<Wallet>());
      expect(changed.time, isA<TimeState>());
      expect(changed.player, isA<PlayerState>());
      expect(changed.unlocks, isA<UnlockState>());
      expect(changed.room, isA<RoomState>());
      expect(changed.wallet.coins, 725);
      expect(changed.settings.language, 'en');
      expect(changed.room.plantSlots, 2);
      expect(original.wallet.coins, 500);
      expect(GameState.fromJson(changed.toJson()).toJson(), changed.toJson());
    },
  );
}

import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/core/state/game_state_models.dart';

void main() {
  test('legacy settings get defaults; new fields round-trip', () {
    final legacy = GameSettings.fromJson({
      'language': 'de',
      'examsEnabled': true,
    });
    expect(legacy.musicVolume, GameSettings.defaultMusicVolume);
    expect(legacy.sfxVolume, GameSettings.defaultSfxVolume);
    expect(legacy.remindersEnabled, isFalse);
    final next = legacy.copyWith(
      musicVolume: 0.1,
      sfxVolume: 1,
      remindersEnabled: true,
    );
    final back = GameSettings.fromJson(next.toJson());
    expect(
      (back.musicVolume, back.sfxVolume, back.remindersEnabled),
      (0.1, 1.0, true),
    );
  });

  test('invalid values are rejected', () {
    expect(
      () => GameSettings.fromJson({
        'language': 'de',
        'examsEnabled': true,
        'musicVolume': 2,
      }),
      throwsFormatException,
    );
    expect(
      () => GameSettings.fromJson({
        'language': 'de',
        'examsEnabled': true,
        'remindersEnabled': 'x',
      }),
      throwsFormatException,
    );
    expect(
      () => GameSettings(language: 'de', examsEnabled: true, sfxVolume: -1),
      throwsArgumentError,
    );
  });
}

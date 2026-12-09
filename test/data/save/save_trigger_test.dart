import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/core/random/seeded_rng.dart';
import 'package:growcrafter_academy/core/state/game_state.dart';
import 'package:growcrafter_academy/data/save/save_repository.dart';
import 'package:growcrafter_academy/data/save/save_trigger.dart';

void main() {
  late Directory temporaryDirectory;
  late SaveRepository repository;

  GameState createState(int seed) => GameState.initial(
    nowUtc: DateTime.utc(2026, 12, 7, 12),
    rng: SeededRng(seed),
  );

  setUp(() async {
    temporaryDirectory = await Directory.systemTemp.createTemp(
      'growcrafter_trigger_test_',
    );
    repository = SaveRepository(directory: temporaryDirectory);
  });

  tearDown(() async {
    await temporaryDirectory.delete(recursive: true);
  });

  test('debounces foreground saves and persists the latest state', () async {
    final trigger =
        DebouncedSaveTrigger(
            repository: repository,
            debounceDuration: const Duration(milliseconds: 10),
          )
          ..schedule(createState(1))
          ..schedule(createState(2));
    await Future<void>.delayed(const Duration(milliseconds: 30));
    await trigger.flush();

    expect((await repository.load())?.toJson(), createState(2).toJson());
    await trigger.dispose();
  });

  test('immediate saves cancel a pending debounced save', () async {
    final trigger = DebouncedSaveTrigger(
      repository: repository,
      debounceDuration: const Duration(milliseconds: 20),
    )..schedule(createState(1));
    await trigger.saveImmediately(createState(2));
    await Future<void>.delayed(const Duration(milliseconds: 40));

    expect((await repository.load())?.toJson(), createState(2).toJson());
    await trigger.dispose();
  });

  test('dispose flushes a pending save', () async {
    final trigger = DebouncedSaveTrigger(
      repository: repository,
      debounceDuration: const Duration(seconds: 1),
    )..schedule(createState(3));
    await trigger.dispose();

    expect((await repository.load())?.toJson(), createState(3).toJson());
  });
  test('throttles repeated updates without resetting the first interval', () async {
    final trigger = DebouncedSaveTrigger(
      repository: repository,
      debounceDuration: const Duration(milliseconds: 40),
    )..schedule(createState(30));

    await Future<void>.delayed(const Duration(milliseconds: 25));
    trigger.schedule(createState(31));
    await Future<void>.delayed(const Duration(milliseconds: 25));

    expect(repository.saveFile.existsSync(), isTrue);
    expect((await repository.load())?.toJson(), createState(31).toJson());
    await trigger.dispose();
  });

}

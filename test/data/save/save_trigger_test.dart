import 'dart:io';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/core/events/game_event.dart';
import 'package:growcrafter_academy/core/random/seeded_rng.dart';
import 'package:growcrafter_academy/core/state/game_state.dart';
import 'package:growcrafter_academy/data/save/save_repository.dart';
import 'package:growcrafter_academy/data/save/save_trigger.dart';

final class RecordingSaveWriter implements SaveWriter {
  final List<GameState> snapshots = [];

  @override
  Future<void> save(GameState state) async {
    snapshots.add(state);
  }
}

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

  test('throttles foreground saves and persists the latest state', () async {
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


  test('100 updates across 70 seconds trigger one throttled save', () {
    fakeAsync((async) {
      final writer = RecordingSaveWriter();
      final trigger = DebouncedSaveTrigger(
        repository: writer,
        debounceDuration: const Duration(seconds: 60),
      );

      for (var index = 0; index < 100; index++) {
        trigger.schedule(createState(index));
        async.elapse(const Duration(milliseconds: 700));
      }
      async.flushMicrotasks();

      expect(writer.snapshots, hasLength(1));
    });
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

  test(
    'throttles repeated updates without resetting the first interval',
    () async {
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
    },
  );

  test(
    'reports scheduled failures and propagates immediate failures',
    () async {
      final blocker = File(
        temporaryDirectory.uri.resolve('not_a_directory').toFilePath(),
      );
      await blocker.writeAsString('occupied');
      final failingRepository = SaveRepository(
        directory: Directory(blocker.path),
      );
      final events = <GameEvent>[];
      final trigger = DebouncedSaveTrigger(
        repository: failingRepository,
        debounceDuration: const Duration(milliseconds: 10),
        onEvent: events.add,
      )..schedule(createState(40));

      await Future<void>.delayed(const Duration(milliseconds: 30));

      expect(events, contains(isA<SaveFailed>()));
      await expectLater(
        trigger.saveImmediately(createState(41)),
        throwsA(isA<FileSystemException>()),
      );
      await trigger.dispose();
    },
  );

  test('retries a scheduled save after storage becomes available', () async {
    final blocker = File(
      temporaryDirectory.uri.resolve('blocked_directory').toFilePath(),
    );
    await blocker.writeAsString('occupied');
    final retryRepository = SaveRepository(directory: Directory(blocker.path));
    final events = <GameEvent>[];
    final trigger = DebouncedSaveTrigger(
      repository: retryRepository,
      debounceDuration: const Duration(milliseconds: 10),
      onEvent: events.add,
    )..schedule(createState(42));

    await Future<void>.delayed(const Duration(milliseconds: 25));
    expect(events, contains(isA<SaveFailed>()));

    await blocker.delete();
    await Future<void>.delayed(const Duration(milliseconds: 30));

    expect(retryRepository.saveFile.existsSync(), isTrue);
    expect((await retryRepository.load())?.toJson(), createState(42).toJson());
    await trigger.dispose();
  });
}

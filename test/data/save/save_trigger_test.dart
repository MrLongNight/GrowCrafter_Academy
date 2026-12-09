import 'dart:async';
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

final class FailOnceSaveWriter implements SaveWriter {
  final List<GameState> snapshots = [];
  bool _failNext = true;

  @override
  Future<void> save(GameState state) async {
    if (_failNext) {
      _failNext = false;
      throw const FileSystemException('Temporary storage failure');
    }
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
      final trigger = DebouncedSaveTrigger(repository: writer);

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

  test('throttles repeated updates without resetting the first interval', () {
    fakeAsync((async) {
      final writer = RecordingSaveWriter();
      final trigger = DebouncedSaveTrigger(
        repository: writer,
        debounceDuration: const Duration(milliseconds: 40),
      )..schedule(createState(30));

      async.elapse(const Duration(milliseconds: 25));
      trigger.schedule(createState(31));
      async
        ..elapse(const Duration(milliseconds: 14))
        ..flushMicrotasks();
      expect(writer.snapshots, isEmpty);

      async
        ..elapse(const Duration(milliseconds: 1))
        ..flushMicrotasks();
      expect(writer.snapshots, hasLength(1));
      expect(writer.snapshots.single.toJson(), createState(31).toJson());
      unawaited(trigger.dispose());
      async.flushMicrotasks();
    });
  });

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

  test('retries a scheduled save after a transient storage failure', () {
    fakeAsync((async) {
      final writer = FailOnceSaveWriter();
      final events = <GameEvent>[];
      final trigger = DebouncedSaveTrigger(
        repository: writer,
        debounceDuration: const Duration(milliseconds: 10),
        onEvent: events.add,
      )..schedule(createState(42));

      async
        ..elapse(const Duration(milliseconds: 10))
        ..flushMicrotasks();
      expect(events, contains(isA<SaveFailed>()));
      expect(writer.snapshots, isEmpty);

      async
        ..elapse(const Duration(milliseconds: 10))
        ..flushMicrotasks();
      expect(writer.snapshots, hasLength(1));
      expect(writer.snapshots.single.toJson(), createState(42).toJson());
      unawaited(trigger.dispose());
      async.flushMicrotasks();
    });
  });
}

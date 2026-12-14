import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/core/events/game_event.dart';
import 'package:growcrafter_academy/core/random/seeded_rng.dart';
import 'package:growcrafter_academy/core/state/game_state.dart';
import 'package:growcrafter_academy/data/logging/memory_app_logger.dart';
import 'package:growcrafter_academy/data/save/save_repository.dart';

void main() {
  late Directory temporaryDirectory;
  late SaveRepository repository;
  late List<GameEvent> events;
  late MemoryAppLogger logger;

  GameState createState(int seed) => GameState.initial(
    nowUtc: DateTime.utc(2026, 12, 7, 12),
    rng: SeededRng(seed),
  );

  setUp(() async {
    temporaryDirectory = await Directory.systemTemp.createTemp(
      'growcrafter_save_test_',
    );
    events = <GameEvent>[];
    logger = MemoryAppLogger();
    repository = SaveRepository(
      directory: temporaryDirectory,
      onEvent: events.add,
      logger: logger,
    );
  });

  tearDown(() async {
    await temporaryDirectory.delete(recursive: true);
  });

  test('saves and restores the complete game state', () async {
    final state = createState(42);

    await repository.save(state);
    final restored = await repository.load();

    expect(restored?.toJson(), state.toJson());
  });

  test('emits a warning for implausible restored timestamps', () async {
    final json = createState(13).toJson()
      ..['lastSeenUtc'] = DateTime.utc(2026, 12, 7, 12, 10).toIso8601String();
    final restored = GameState.fromJson(json);

    final warnings = repository.validateRestore(
      restored,
      nowUtc: DateTime.utc(2026, 12, 7, 12),
    );

    expect(warnings, [SaveRestoreWarningReason.lastSeenInFuture]);
    expect(events, contains(isA<SaveRestoreWarning>()));
  });

  test('logs save size and keeps it below the Android backup quota', () async {
    await repository.save(createState(18));
    final size = await repository.saveFile.length();

    expect(size, lessThan(SaveRepository.androidBackupQuotaBytes));
    expect(
      logger.recentEntries.any(
        (entry) => entry.contains('Savegame size: $size bytes'),
      ),
      isTrue,
    );
  });

  test('keeps the previous valid save as a backup', () async {
    final first = createState(1);
    final second = createState(2);

    await repository.save(first);
    await repository.save(second);

    expect(repository.backupFile.existsSync(), isTrue);
    expect((await repository.load())?.toJson(), second.toJson());
  });

  test('recovers the backup when the primary save is corrupted', () async {
    final original = createState(7);
    await repository.save(original);
    await repository.save(createState(8));
    await repository.saveFile.writeAsString('{broken json');

    final restored = await repository.load();

    expect(restored?.toJson(), original.toJson());
    expect(events, contains(isA<SaveRecovered>()));
  });

  test('recovers the backup when the primary file is missing', () async {
    final original = createState(20);
    await repository.save(original);
    await repository.save(createState(21));
    await repository.saveFile.delete();

    final restored = await repository.load();

    expect(restored?.toJson(), original.toJson());
    expect(repository.saveFile.existsSync(), isTrue);
    expect(events, contains(isA<SaveRecovered>()));
  });

  test('detects payload changes when the checksum is not updated', () async {
    await repository.save(createState(12));
    final envelope = jsonDecode(
      await repository.saveFile.readAsString(),
    ) as Map<String, Object?>;
    final payload = envelope['payload']! as Map<String, Object?>;
    final wallet = payload['wallet']! as Map<String, Object?>;
    wallet['coins'] = 999999;
    await repository.saveFile.writeAsString(jsonEncode(envelope));

    await expectLater(repository.load(), throwsFormatException);
  });

  test(
    'keeps the previous save readable after an interrupted temp write',
    () async {
      final original = createState(15);
      await repository.save(original);
      final temporary = File(
        temporaryDirectory.uri.resolve('save.json.tmp').toFilePath(),
      );
      await temporary.writeAsString('{incomplete');

      expect((await repository.load())?.toJson(), original.toJson());
    },
  );

  test(
    'deletes primary, backup, and interrupted temporary save files',
    () async {
      await repository.save(createState(27));
      await repository.save(createState(28));
      final temporary = File(
        temporaryDirectory.uri.resolve('save.json.tmp').toFilePath(),
      );
      await temporary.writeAsString('{interrupted');

      await repository.deleteSave();

      expect(repository.saveFile.existsSync(), isFalse);
      expect(repository.backupFile.existsSync(), isFalse);
      expect(temporary.existsSync(), isFalse);
      expect(await repository.load(), isNull);
    },
  );

  test('returns null when no primary or backup save exists', () async {
    expect(await repository.load(), isNull);
  });

  test('exports a valid save to a caller-selected file', () async {
    final state = createState(9);
    await repository.save(state);
    final destination = File(
      temporaryDirectory.uri.resolve('exports/manual-save.json').toFilePath(),
    );

    await repository.exportToFile(destination);

    expect(destination.existsSync(), isTrue);
    expect(
      jsonDecode(await destination.readAsString()),
      isA<Map<String, Object?>>(),
    );
  });

  test('imports a valid exported save and persists it', () async {
    final state = createState(10);
    final source = File(
      temporaryDirectory.uri.resolve('incoming-save.json').toFilePath(),
    );
    await source.writeAsString(jsonEncode(state.toJson()));

    final imported = await repository.importFromFile(source);

    expect(imported.toJson(), state.toJson());
    expect((await repository.load())?.toJson(), state.toJson());
  });

  test('rejects invalid imports without replacing the existing save', () async {
    final original = createState(11);
    await repository.save(original);
    final invalid = File(
      temporaryDirectory.uri.resolve('invalid-save.json').toFilePath(),
    );
    await invalid.writeAsString('{invalid');

    await expectLater(
      repository.importFromFile(invalid),
      throwsFormatException,
    );
    expect((await repository.load())?.toJson(), original.toJson());
  });

  test(
    'serializes concurrent writes and preserves the final snapshot',
    () async {
      final first = createState(31);
      final second = createState(32);
      final third = createState(33);

      await Future.wait([
        repository.save(first),
        repository.save(second),
        repository.save(third),
      ]);

      expect((await repository.load())?.toJson(), third.toJson());
    },
  );
}

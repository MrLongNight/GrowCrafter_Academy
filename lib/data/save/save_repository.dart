// File operations stay asynchronous to avoid blocking the Flutter UI isolate.
// ignore_for_file: avoid_slow_async_io

import 'dart:convert';
import 'dart:io';

import 'package:growcrafter_academy/core/events/game_event.dart';
import 'package:growcrafter_academy/core/services/app_logger.dart';
import 'package:growcrafter_academy/core/state/game_state.dart';
import 'package:growcrafter_academy/core/state/save_restore_validator.dart';
import 'package:path_provider/path_provider.dart';

/// Minimal write contract consumed by the save scheduler.
abstract interface class SaveWriter {
  /// Persists one immutable game snapshot.
  Future<void> save(GameState state);
}

/// Persists immutable game snapshots with atomic replacement and one backup.
final class SaveRepository implements SaveWriter {
  /// Creates a repository in an injected directory (also used by tests).
  new({required this.directory, this.onEvent, this.logger});

  /// Resolves the platform application-support directory.
  static Future<SaveRepository> inApplicationSupport({
    AppLogger? logger,
    void Function(GameEvent event)? onEvent,
  }) async {
    final support = await getApplicationSupportDirectory();
    return SaveRepository(
      directory: Directory(support.uri.resolve('saves/').toFilePath()),
      logger: logger,
      onEvent: onEvent,
    );
  }

  /// Directory containing the active save and its backup.
  final Directory directory;

  /// Receives typed events produced by save recovery or restore validation.
  final void Function(GameEvent event)? onEvent;

  /// Optional logger for non-sensitive persistence diagnostics.
  final AppLogger? logger;

  /// Android Auto Backup's documented per-app backup quota.
  static const int androidBackupQuotaBytes = 25 * 1024 * 1024;

  /// Active save file.
  File get saveFile => File(directory.uri.resolve('save.json').toFilePath());

  /// Previous valid save file.
  File get backupFile =>
      File(directory.uri.resolve('save.json.bak').toFilePath());

  Future<void> _writeQueue = Future<void>.value();

  /// Serializes writes so callers cannot race on the shared temporary file.
  @override
  Future<void> save(GameState state) {
    final write = _writeQueue.then((_) => _save(state));
    _writeQueue = write.then<void>(
      (_) {},
      onError: (Object _, StackTrace _) {},
    );
    return write;
  }

  /// Writes [state] through a flushed temporary file before replacing the save.
  Future<void> _save(GameState state) async {
    await directory.create(recursive: true);
    final payload = state.toJson();
    final payloadJson = jsonEncode(payload);
    final envelope = <String, Object?>{
      'formatVersion': 1,
      'checksum': _checksum(payloadJson),
      'payload': payload,
    };
    final temporary = _temporaryFile;

    await temporary.writeAsString(jsonEncode(envelope), flush: true);
    final sizeBytes = await temporary.length();

    try {
      if (await saveFile.exists()) {
        if (await backupFile.exists()) {
          await backupFile.delete();
        }
        await saveFile.rename(backupFile.path);
      }
      await temporary.rename(saveFile.path);
    } on Object {
      if (!await saveFile.exists() && await backupFile.exists()) {
        await backupFile.rename(saveFile.path);
      }
      rethrow;
    } finally {
      if (await temporary.exists()) {
        await temporary.delete();
      }
    }
    logger?.info('Savegame size: $sizeBytes bytes', tag: 'SaveRepository');
  }

  /// Deletes the active save, backup, and any interrupted temporary write.
  Future<void> deleteSave() async {
    await _writeQueue;
    for (final file in [saveFile, backupFile, _temporaryFile]) {
      if (await file.exists()) await file.delete();
    }
  }

  File get _temporaryFile =>
      File(directory.uri.resolve('save.json.tmp').toFilePath());

  /// Loads the active save, recovering from the backup if it is corrupt.
  Future<GameState?> load() async {
    if (await saveFile.exists()) {
      try {
        return await _readSave(saveFile);
      } on Object {
        if (!await backupFile.exists()) {
          rethrow;
        }
        final recovered = await _readSave(backupFile);
        await backupFile.copy(saveFile.path);
        onEvent?.call(const SaveRecovered());
        return recovered;
      }
    }
    if (await backupFile.exists()) {
      final recovered = await _readSave(backupFile);
      await backupFile.copy(saveFile.path);
      onEvent?.call(const SaveRecovered());
      return recovered;
    }
    return null;
  }

  /// Loads a save and checks its UTC timestamps against the injected clock.
  ///
  /// Call this from application startup after Android Auto Backup may have
  /// restored the application-support directory.
  Future<GameState?> loadAndValidate({required DateTime nowUtc}) async {
    final state = await load();
    if (state != null) {
      validateRestore(state, nowUtc: nowUtc);
    }
    return state;
  }

  /// Validates restored timestamps and emits one typed event per warning.
  List<SaveRestoreWarningReason> validateRestore(
    GameState state, {
    required DateTime nowUtc,
  }) {
    final warnings = SaveRestoreValidator.inspect(state: state, nowUtc: nowUtc);
    for (final warning in warnings) {
      onEvent?.call(SaveRestoreWarning(reason: warning));
    }
    return warnings;
  }

  /// Copies the current persisted save to [destination].
  Future<File> exportToFile(File destination) async {
    if (!await saveFile.exists()) {
      throw const FileSystemException('No save file exists to export.');
    }
    await destination.parent.create(recursive: true);
    return await saveFile.copy(destination.path);
  }

  /// Validates [source] before replacing the current save.
  Future<GameState> importFromFile(File source) async {
    final decoded = jsonDecode(await source.readAsString());
    if (decoded is! Map) {
      throw const FormatException('Imported save must be a JSON object.');
    }
    final json = <String, Object?>{};
    for (final entry in decoded.entries) {
      if (entry.key is! String) {
        throw const FormatException('Imported save keys must be strings.');
      }
      json[entry.key as String] = entry.value;
    }

    final state = json.containsKey('payload')
        ? _decodeEnvelope(json)
        : GameState.fromJson(json);
    await save(state);
    return state;
  }

  Future<GameState> _readSave(File file) async {
    final decoded = jsonDecode(await file.readAsString());
    if (decoded is! Map) {
      throw const FormatException('Save file must contain a JSON object.');
    }
    final json = <String, Object?>{};
    for (final entry in decoded.entries) {
      if (entry.key is! String) {
        throw const FormatException('Save keys must be strings.');
      }
      json[entry.key as String] = entry.value;
    }
    if (json.containsKey('payload')) {
      return _decodeEnvelope(json);
    }
    return GameState.fromJson(json);
  }

  GameState _decodeEnvelope(Map<String, Object?> envelope) {
    if (envelope['formatVersion'] != 1 ||
        envelope['checksum'] is! String ||
        envelope['payload'] is! Map) {
      throw const FormatException('Invalid save envelope.');
    }
    final payload = <String, Object?>{};
    final rawPayload = envelope['payload']! as Map;
    for (final entry in rawPayload.entries) {
      if (entry.key is! String) {
        throw const FormatException('Save payload keys must be strings.');
      }
      payload[entry.key as String] = entry.value;
    }
    final actualChecksum = _checksum(jsonEncode(payload));
    if (actualChecksum != envelope['checksum']) {
      throw const FormatException('Save checksum does not match.');
    }
    return GameState.fromJson(payload);
  }

  static String _checksum(String value) {
    const mask = 0xffffffff;
    var hash = 0x811c9dc5;
    for (final byte in utf8.encode(value)) {
      hash = ((hash ^ byte) * 0x01000193) & mask;
    }
    return hash.toRadixString(16).padLeft(16, '0');
  }
}

import 'dart:async';
import 'dart:collection';
import 'dart:convert';
import 'dart:io';

import 'package:growcrafter_academy/core/services/app_logger.dart';
import 'package:growcrafter_academy/data/logging/log_redactor.dart';
import 'package:logging/logging.dart' as logging;

/// Writes log entries to disk and retains a bounded in-memory history.
///
/// The active file and two rotated files form a three-file retention window.
/// Each file is limited to 1 MiB by default.
class FileAppLogger implements AppLogger {
  /// Creates a file logger using the supplied directory.
  factory FileAppLogger({
    required Directory logDirectory,
    String loggerName = 'GrowCrafterAcademy',
    bool releaseMode = false,
    int maxEntries = 2000,
    int maxFileBytes = 1024 * 1024,
    int maxFiles = 3,
    LogRedactor redactor = redactSensitiveData,
  }) {
    if (maxEntries < 1) {
      throw ArgumentError.value(maxEntries, 'maxEntries', 'Must be positive.');
    }
    if (maxFileBytes < 1) {
      throw ArgumentError.value(maxFileBytes, 'maxFileBytes', 'Must be positive.');
    }
    if (maxFiles < 1) {
      throw ArgumentError.value(maxFiles, 'maxFiles', 'Must be positive.');
    }

    final backend = logging.Logger(loggerName)
      ..level = releaseMode ? logging.Level.INFO : logging.Level.ALL;

    late final FileAppLogger instance;
    final subscription = backend.onRecord.listen((record) {
      final buffer = StringBuffer()
        ..write(record.time.toUtc().toIso8601String())
        ..write(' ')
        ..write(record.level.name)
        ..write(' ')
        ..write(record.message);

      if (record.error != null) {
        buffer
          ..write('\nerror: ')
          ..write(record.error);
      }
      if (record.stackTrace != null) {
        buffer
          ..write('\n')
          ..write(record.stackTrace);
      }

      instance._acceptRecord(redactor(buffer.toString()));
    });

    instance = FileAppLogger._(
      directory: logDirectory,
      backend: backend,
      subscription: subscription,
      maxEntries: maxEntries,
      maxFileBytes: maxFileBytes,
      maxFiles: maxFiles,
    );
    return instance;
  }

  FileAppLogger._({
    required Directory directory,
    required logging.Logger backend,
    required StreamSubscription<logging.LogRecord> subscription,
    required int maxEntries,
    required int maxFileBytes,
    required int maxFiles,
  }) : logDirectory = directory,
       _backend = backend,
       _subscription = subscription,
       _maxEntries = maxEntries,
       _maxFileBytes = maxFileBytes,
       _maxFiles = maxFiles;

  /// Directory containing the active and rotated log files.
  final Directory logDirectory;

  final logging.Logger _backend;
  final StreamSubscription<logging.LogRecord> _subscription;
  final int _maxEntries;
  final int _maxFileBytes;
  final int _maxFiles;
  final Queue<String> _entries = Queue<String>();

  Future<void> _pendingWrites = Future<void>.value();
  Object? _lastWriteError;
  bool _closed = false;

  /// Most recent redacted entries, oldest first.
  List<String> get recentEntries => List<String>.unmodifiable(_entries);

  /// The active log file.
  File get activeLogFile =>
      File(logDirectory.path + Platform.pathSeparator + 'app.log');

  @override
  void debug(String message, {required String tag, Object? error, StackTrace? stackTrace}) {
    _record(logging.Level.FINE, message, tag: tag, error: error, stackTrace: stackTrace);
  }

  @override
  void info(String message, {required String tag, Object? error, StackTrace? stackTrace}) {
    _record(logging.Level.INFO, message, tag: tag, error: error, stackTrace: stackTrace);
  }

  @override
  void warning(String message, {required String tag, Object? error, StackTrace? stackTrace}) {
    _record(logging.Level.WARNING, message, tag: tag, error: error, stackTrace: stackTrace);
  }

  @override
  void error(String message, {required String tag, Object? error, StackTrace? stackTrace}) {
    _record(logging.Level.SEVERE, message, tag: tag, error: error, stackTrace: stackTrace);
  }

  /// Waits until all queued records have been written.
  Future<void> flush() async {
    await _pendingWrites;
    final writeError = _lastWriteError;
    if (writeError != null) {
      throw FileSystemException(
        'One or more log records could not be written: $writeError',
        logDirectory.path,
      );
    }
  }

  /// Returns the active log file after pending records are written.
  Future<File> exportLogFile() async {
    await flush();
    await logDirectory.create(recursive: true);
    final file = activeLogFile;
    if (!await file.exists()) {
      await file.create(recursive: true);
    }
    return file;
  }

  /// Stops accepting records and waits for pending writes.
  Future<void> close() async {
    if (_closed) {
      return;
    }
    _closed = true;
    await _subscription.cancel();
    await flush();
  }

  void _record(
    logging.Level level,
    String message, {
    required String tag,
    Object? error,
    StackTrace? stackTrace,
  }) {
    if (!_closed) {
      _backend.log(level, '[$tag] $message', error, stackTrace);
    }
  }

  void _acceptRecord(String entry) {
    if (_closed) {
      return;
    }
    _entries.addLast(entry);
    if (_entries.length > _maxEntries) {
      _entries.removeFirst();
    }

    _pendingWrites = _pendingWrites.then((_) async {
      try {
        await _appendEntry(entry);
      } on Object catch (error) {
        _lastWriteError ??= error;
      }
    });
  }

  Future<void> _appendEntry(String entry) async {
    await logDirectory.create(recursive: true);
    final data = utf8.encode('$entry\n');
    final activeFile = activeLogFile;

    if (await activeFile.exists()) {
      final currentLength = await activeFile.length();
      if (currentLength > 0 && currentLength + data.length > _maxFileBytes) {
        await _rotateFiles();
      }
    }

    await activeLogFile.writeAsBytes(data, mode: FileMode.append, flush: true);
  }

  Future<void> _rotateFiles() async {
    for (var index = _maxFiles - 1; index >= 1; index--) {
      final source = index == 1 ? activeLogFile : _backupFile(index - 1);
      final destination = _backupFile(index);
      if (await destination.exists()) {
        await destination.delete();
      }
      if (await source.exists()) {
        await source.rename(destination.path);
      }
    }
    if (_maxFiles == 1 && await activeLogFile.exists()) {
      await activeLogFile.delete();
    }
  }

  File _backupFile(int index) =>
      File(logDirectory.path + Platform.pathSeparator + 'app.' + index.toString() + '.log');
}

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
  new({
    required this.logDirectory,
    String loggerName = 'GrowCrafterAcademy',
    bool releaseMode = false,
    int maxEntries = 2000,
    int maxFileBytes = 1024 * 1024,
    int maxFiles = 3,
    LogRedactor redactor = redactSensitiveData,
  }) : _backend = _createBackend(loggerName, releaseMode),
       _maxEntries = maxEntries,
       _maxFileBytes = maxFileBytes,
       _maxFiles = maxFiles {
    if (maxEntries < 1) {
      throw ArgumentError.value(maxEntries, 'maxEntries', 'Must be positive.');
    }
    if (maxFileBytes < 1) {
      throw ArgumentError.value(
        maxFileBytes,
        'maxFileBytes',
        'Must be positive.',
      );
    }
    if (maxFiles < 1) {
      throw ArgumentError.value(maxFiles, 'maxFiles', 'Must be positive.');
    }

    _subscription = _backend.onRecord.listen((record) {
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

      _acceptRecord(redactor(buffer.toString()));
    });
  }

  static logging.Logger _createBackend(String loggerName, bool releaseMode) {
    logging.hierarchicalLoggingEnabled = true;
    return logging.Logger(loggerName)
      ..level = releaseMode ? logging.Level.INFO : logging.Level.ALL;
  }

  /// Directory containing the active and rotated log files.
  final Directory logDirectory;

  final logging.Logger _backend;
  final int _maxEntries;
  final int _maxFileBytes;
  final int _maxFiles;
  final Queue<String> _entries = Queue<String>();
  late final StreamSubscription<logging.LogRecord> _subscription;

  Future<void> _pendingWrites = Future<void>.value();
  Object? _lastWriteError;
  bool _closed = false;

  /// Most recent redacted entries, oldest first.
  List<String> get recentEntries => List<String>.unmodifiable(_entries);

  /// The active log file.
  File get activeLogFile =>
      File(logDirectory.uri.resolve('app.log').toFilePath());

  @override
  void debug(
    String message, {
    required String tag,
    Object? error,
    StackTrace? stackTrace,
  }) {
    _record(
      logging.Level.FINE,
      message,
      tag: tag,
      error: error,
      stackTrace: stackTrace,
    );
  }

  @override
  void info(
    String message, {
    required String tag,
    Object? error,
    StackTrace? stackTrace,
  }) {
    _record(
      logging.Level.INFO,
      message,
      tag: tag,
      error: error,
      stackTrace: stackTrace,
    );
  }

  @override
  void warning(
    String message, {
    required String tag,
    Object? error,
    StackTrace? stackTrace,
  }) {
    _record(
      logging.Level.WARNING,
      message,
      tag: tag,
      error: error,
      stackTrace: stackTrace,
    );
  }

  @override
  void error(
    String message, {
    required String tag,
    Object? error,
    StackTrace? stackTrace,
  }) {
    _record(
      logging.Level.SEVERE,
      message,
      tag: tag,
      error: error,
      stackTrace: stackTrace,
    );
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
  ///
  /// The returned file can be handed to the platform share sheet.
  Future<File> exportLogFile() async {
    await flush();
    await logDirectory.create(recursive: true);
    final file = activeLogFile;
    if (!file.existsSync()) {
      file.createSync(recursive: true);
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

    if (activeFile.existsSync()) {
      final currentLength = activeFile.lengthSync();
      if (currentLength > 0 && currentLength + data.length > _maxFileBytes) {
        _rotateFiles();
      }
    }

    await activeLogFile.writeAsBytes(
      data,
      mode: FileMode.append,
      flush: true,
    );
  }

  void _rotateFiles() {
    for (var index = _maxFiles - 1; index >= 1; index--) {
      final source = index == 1
          ? activeLogFile
          : _backupFile(index - 1);
      final destination = _backupFile(index);

      if (destination.existsSync()) {
        destination.deleteSync();
      }
      if (source.existsSync()) {
        source.renameSync(destination.path);
      }
    }
    if (_maxFiles == 1 && activeLogFile.existsSync()) {
      activeLogFile.deleteSync();
    }
  }

  File _backupFile(int index) =>
      File(logDirectory.uri.resolve('app.$index.log').toFilePath());
}

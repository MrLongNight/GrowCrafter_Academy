import 'dart:async';
import 'dart:collection';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:growcrafter_academy/core/services/app_logger.dart';
import 'package:growcrafter_academy/data/logging/log_redactor.dart';
import 'package:logging/logging.dart' as logging;

/// Writes log entries to disk and retains a bounded in-memory history.
///
/// The active file and rotated files form a bounded retention window. Writes
/// are buffered for 250 ms or 50 entries, whichever happens first.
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

  static const _batchInterval = Duration(milliseconds: 250);
  static const _maxBatchEntries = 50;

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
  final Queue<String> _pendingEntries = Queue<String>();
  late final StreamSubscription<logging.LogRecord> _subscription;

  Future<void> _pendingWrites = Future<void>.value();
  Timer? _batchTimer;
  Object? _lastWriteError;
  bool _closed = false;

  /// Most recent redacted entries and logger warnings, oldest first.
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

  /// Writes every buffered entry and reports an unresolved disk error.
  Future<void> flush() async {
    _batchTimer?.cancel();
    _batchTimer = null;
    _enqueueDrain();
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
    _batchTimer?.cancel();
    _batchTimer = null;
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
    _addMemoryEntry(entry);
    _pendingEntries.addLast(entry);

    if (_pendingEntries.length >= _maxBatchEntries) {
      _batchTimer?.cancel();
      _batchTimer = null;
      _enqueueDrain();
    } else {
      _batchTimer ??= Timer(_batchInterval, () {
        _batchTimer = null;
        _enqueueDrain();
      });
    }
  }

  void _addMemoryEntry(String entry) {
    _entries.addLast(entry);
    if (_entries.length > _maxEntries) {
      _entries.removeFirst();
    }
  }

  void _enqueueDrain() {
    if (_pendingEntries.isEmpty) {
      return;
    }
    _pendingWrites = _pendingWrites.then((_) => _drainPendingEntries());
  }

  Future<void> _drainPendingEntries() async {
    try {
      await logDirectory.create(recursive: true);
      while (_pendingEntries.isNotEmpty) {
        final batch = _pendingEntries.toList(growable: false);
        final writtenCount = await _writeNextBatchSegment(batch);
        for (var index = 0; index < writtenCount; index++) {
          _pendingEntries.removeFirst();
        }
      }

      if (_lastWriteError != null) {
        _lastWriteError = null;
        _addMemoryEntry(
          '${DateTime.now().toUtc().toIso8601String()} WARNING '
          'Log storage recovered; buffered entries were written.',
        );
      }
    } on Object catch (error) {
      _lastWriteError = error;
      _addMemoryEntry(
        '${DateTime.now().toUtc().toIso8601String()} WARNING '
        'Log write failed; entries remain buffered for retry: $error',
      );
    }
  }

  /// Writes one file-sized segment and returns the number of entries consumed.
  ///
  /// A batch crossing a rotation boundary is split into file-sized segments;
  /// each segment is appended with one write and one flush.
  Future<int> _writeNextBatchSegment(List<String> batch) async {
    var currentLength = activeLogFile.existsSync()
        ? activeLogFile.lengthSync()
        : 0;
    final firstEntry = utf8.encode('${batch.first}\n');

    if (currentLength > 0 &&
        currentLength + firstEntry.length > _maxFileBytes) {
      _rotateFiles();
      currentLength = 0;
    }

    final segment = BytesBuilder(copy: false);
    var consumed = 0;
    for (final entry in batch) {
      final data = utf8.encode('$entry\n');
      if (consumed > 0 && currentLength + data.length > _maxFileBytes) {
        break;
      }
      segment.add(data);
      currentLength += data.length;
      consumed++;
    }

    final handle = await activeLogFile.open(mode: FileMode.append);
    try {
      await handle.writeFrom(segment.takeBytes());
      await handle.flush();
    } finally {
      await handle.close();
    }
    return consumed;
  }

  void _rotateFiles() {
    for (var index = _maxFiles - 1; index >= 1; index--) {
      final source = index == 1 ? activeLogFile : _backupFile(index - 1);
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

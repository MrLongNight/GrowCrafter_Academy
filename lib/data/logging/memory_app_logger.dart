import 'dart:collection';

import 'package:growcrafter_academy/core/services/app_logger.dart';
import 'package:growcrafter_academy/data/logging/log_redactor.dart';

/// In-memory fallback used when the platform support directory is unavailable.
class MemoryAppLogger implements AppLogger {
  /// Creates a bounded in-memory logger.
  MemoryAppLogger({
    bool releaseMode = false,
    int maxEntries = 2000,
    LogRedactor redactor = redactSensitiveData,
  }) : _releaseMode = releaseMode,
       _maxEntries = maxEntries,
       _redactor = redactor {
    if (maxEntries < 1) {
      throw ArgumentError.value(maxEntries, 'maxEntries', 'Must be positive.');
    }
  }

  final bool _releaseMode;
  final int _maxEntries;
  final LogRedactor _redactor;
  final Queue<String> _entries = Queue<String>();

  /// Recent redacted entries, oldest first.
  List<String> get recentEntries => List<String>.unmodifiable(_entries);

  @override
  void debug(String message, {required String tag, Object? error, StackTrace? stackTrace}) {
    if (!_releaseMode) {
      _append('DEBUG', message, tag, error, stackTrace);
    }
  }

  @override
  void info(String message, {required String tag, Object? error, StackTrace? stackTrace}) {
    _append('INFO', message, tag, error, stackTrace);
  }

  @override
  void warning(String message, {required String tag, Object? error, StackTrace? stackTrace}) {
    _append('WARNING', message, tag, error, stackTrace);
  }

  @override
  void error(String message, {required String tag, Object? error, StackTrace? stackTrace}) {
    _append('ERROR', message, tag, error, stackTrace);
  }

  void _append(
    String level,
    String message,
    String tag,
    Object? error,
    StackTrace? stackTrace,
  ) {
    final buffer = StringBuffer('$level [$tag] $message');
    if (error != null) {
      buffer.write('\nerror: $error');
    }
    if (stackTrace != null) {
      buffer.write('\n$stackTrace');
    }
    _entries.addLast(_redactor(buffer.toString()));
    if (_entries.length > _maxEntries) {
      _entries.removeFirst();
    }
  }
}

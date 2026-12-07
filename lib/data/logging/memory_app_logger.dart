import 'dart:collection';

import 'package:growcrafter_academy/core/services/app_logger.dart';
import 'package:growcrafter_academy/data/logging/log_redactor.dart';

/// In-memory fallback used when the platform support directory is unavailable.
class MemoryAppLogger implements AppLogger {
  /// Creates a bounded in-memory logger.
  MemoryAppLogger.new({
    this.releaseMode = const bool.fromEnvironment('dart.vm.product'),
    int maxEntries = 2000,
    this.redactor = redactSensitiveData,
  }) : _maxEntries = maxEntries {
    if (maxEntries < 1) {
      throw ArgumentError.value(maxEntries, 'maxEntries', 'Must be positive.');
    }
  }

  /// Whether debug-level entries are filtered.
  final bool releaseMode;

  /// Redaction hook applied before entries are retained.
  final LogRedactor redactor;

  final int _maxEntries;
  final Queue<String> _entries = Queue<String>();

  /// Recent redacted entries, oldest first.
  List<String> get recentEntries => List<String>.unmodifiable(_entries);

  @override
  void debug(
    String message, {
    required String tag,
    Object? error,
    StackTrace? stackTrace,
  }) {
    if (!releaseMode) {
      _append('DEBUG', message, tag, error, stackTrace);
    }
  }

  @override
  void info(
    String message, {
    required String tag,
    Object? error,
    StackTrace? stackTrace,
  }) {
    _append('INFO', message, tag, error, stackTrace);
  }

  @override
  void warning(
    String message, {
    required String tag,
    Object? error,
    StackTrace? stackTrace,
  }) {
    _append('WARNING', message, tag, error, stackTrace);
  }

  @override
  void error(
    String message, {
    required String tag,
    Object? error,
    StackTrace? stackTrace,
  }) {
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
    _entries.addLast(redactor(buffer.toString()));
    if (_entries.length > _maxEntries) {
      _entries.removeFirst();
    }
  }
}

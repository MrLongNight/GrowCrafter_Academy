import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/core/services/app_logger.dart';

void main() {
  test('AppLogger exposes all four platform-independent log levels', () {
    final logger = _RecordingAppLogger()
      ..debug('debug message', tag: 'test')
      ..info('info message', tag: 'test')
      ..warning('warning message', tag: 'test')
      ..error('error message', tag: 'test');

    expect(logger.messages, [
      'DEBUG:test:debug message',
      'INFO:test:info message',
      'WARNING:test:warning message',
      'ERROR:test:error message',
    ]);
  });
}

class _RecordingAppLogger implements AppLogger {
  final List<String> messages = [];

  @override
  void debug(
    String message, {
    required String tag,
    Object? error,
    StackTrace? stackTrace,
  }) {
    messages.add('DEBUG:$tag:$message');
  }

  @override
  void info(
    String message, {
    required String tag,
    Object? error,
    StackTrace? stackTrace,
  }) {
    messages.add('INFO:$tag:$message');
  }

  @override
  void warning(
    String message, {
    required String tag,
    Object? error,
    StackTrace? stackTrace,
  }) {
    messages.add('WARNING:$tag:$message');
  }

  @override
  void error(
    String message, {
    required String tag,
    Object? error,
    StackTrace? stackTrace,
  }) {
    messages.add('ERROR:$tag:$message');
  }
}

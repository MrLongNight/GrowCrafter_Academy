import 'dart:io';
import 'dart:ui' show PlatformDispatcher;

import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/app/global_error_handlers.dart';
import 'package:growcrafter_academy/data/logging/file_app_logger.dart';
import 'package:growcrafter_academy/data/logging/log_redactor.dart';
import 'package:material_ui/material_ui.dart'
    show FlutterError, FlutterErrorDetails;

void main() {
  late Directory temporaryDirectory;
  FileAppLogger? logger;

  setUp(() async {
    temporaryDirectory = await Directory.systemTemp.createTemp(
      'growcrafter_logging_test_',
    );
  });

  tearDown(() async {
    await logger?.close();
    await temporaryDirectory.delete(recursive: true);
  });

  FileAppLogger createLogger({
    int maxEntries = 2000,
    int maxFileBytes = 1024 * 1024,
    int maxFiles = 3,
    bool releaseMode = false,
  }) {
    logger = FileAppLogger(
      logDirectory: Directory(
        temporaryDirectory.uri.resolve('logs').toFilePath(),
      ),
      loggerName: 'GrowCrafterAcademyTest',
      releaseMode: releaseMode,
      maxEntries: maxEntries,
      maxFileBytes: maxFileBytes,
      maxFiles: maxFiles,
    );
    return logger!;
  }

  test('keeps only the latest 2000 records in the ring buffer', () async {
    final log = createLogger();

    for (var index = 0; index < 2005; index++) {
      log.info('message $index', tag: 'test');
    }

    expect(log.recentEntries, hasLength(2000));
    expect(log.recentEntries.first, contains('message 5'));
    expect(log.recentEntries.last, contains('message 2004'));
  });

  test('rotates files and retains no more than three log files', () async {
    final log = createLogger(maxFileBytes: 120);

    for (var index = 0; index < 12; index++) {
      log.info('rotation entry number $index', tag: 'rotation');
    }
    await log.flush();

    final files = await log.logDirectory
        .list()
        .where((entity) => entity is File)
        .toList();

    expect(files, hasLength(3));
    expect(
      files.map((entity) => entity.uri.pathSegments.last),
      containsAll(['app.log', 'app.1.log', 'app.2.log']),
    );
    for (final entity in files) {
      expect(await (entity as File).length(), lessThanOrEqualTo(120));
    }
  });

  test(
    'retries a failed batch and export succeeds after storage recovers',
    () async {
      final blockedPath = temporaryDirectory.uri
          .resolve('blocked-logs')
          .toFilePath();
      File(blockedPath).writeAsStringSync('not a directory');
      final log = FileAppLogger(
        logDirectory: Directory(blockedPath),
        loggerName: 'GrowCrafterAcademyRecoveryTest',
      );
      logger = log;

      log.error('buffered before recovery', tag: 'recovery');
      await expectLater(log.flush(), throwsA(isA<FileSystemException>()));
      expect(
        log.recentEntries.any((entry) => entry.contains('Log write failed')),
        isTrue,
      );

      File(blockedPath).deleteSync();
      Directory(blockedPath).createSync();
      final exportedFile = await log.exportLogFile();

      expect(exportedFile.existsSync(), isTrue);
      expect(
        exportedFile.readAsStringSync(),
        contains('buffered before recovery'),
      );
      expect(
        log.recentEntries.any(
          (entry) => entry.contains('Log storage recovered'),
        ),
        isTrue,
      );
    },
  );

  test('redacts email addresses and phone numbers before buffering', () async {
    final log = createLogger()
      ..info('contact alice@example.com or +49 170 1234567', tag: 'privacy');

    final entry = log.recentEntries.single;
    expect(entry, contains('[REDACTED_EMAIL]'));
    expect(entry, contains('[REDACTED_PHONE]'));
    expect(entry, isNot(contains('alice@example.com')));
    expect(entry, isNot(contains('+49 170 1234567')));
  });

  test('release mode filters debug entries but retains info', () async {
    final log = createLogger(releaseMode: true)
      ..debug('debug-only', tag: 'level')
      ..info('release-info', tag: 'level');

    expect(log.recentEntries, hasLength(1));
    expect(log.recentEntries.single, contains('release-info'));
  });

  test('exports the active file after all pending writes complete', () async {
    final log = createLogger()..info('exportable entry', tag: 'export');
    final file = await log.exportLogFile();

    expect(file.existsSync(), isTrue);
    expect(file.readAsStringSync(), contains('exportable entry'));
  });

  test('captures a forced Flutter framework error', () async {
    final log = createLogger();
    final registration = registerGlobalErrorHandlers(log);
    addTearDown(registration);

    FlutterError.onError?.call(
      FlutterErrorDetails(
        exception: StateError('forced test failure'),
        stack: StackTrace.current,
      ),
    );
    await log.flush();

    expect(
      log.recentEntries.any((entry) => entry.contains('forced test failure')),
      isTrue,
    );
  });

  test('captures an uncaught asynchronous platform error', () async {
    final log = createLogger();
    final restoreHandlers = registerGlobalErrorHandlers(log);
    addTearDown(restoreHandlers);

    final handled = PlatformDispatcher.instance.onError!(
      StateError('forced asynchronous failure'),
      StackTrace.current,
    );
    await log.flush();

    expect(handled, isTrue);
    expect(
      log.recentEntries.any(
        (entry) => entry.contains('forced asynchronous failure'),
      ),
      isTrue,
    );
  });

  test('supports a custom redaction hook', () async {
    final log = FileAppLogger(
      logDirectory: Directory(
        temporaryDirectory.uri.resolve('custom').toFilePath(),
      ),
      loggerName: 'GrowCrafterAcademyCustomRedactorTest',
      redactor: (value) => value.replaceAll('SECRET', '[MASKED]'),
    );
    logger = log;

    log.warning('SECRET value', tag: 'custom');
    await log.flush();

    expect(log.recentEntries.single, contains('[MASKED]'));
    expect(log.recentEntries.single, isNot(contains('SECRET')));
  });

  test('redaction helper is safe for ordinary text', () {
    expect(redactSensitiveData('Application started'), 'Application started');
  });
}

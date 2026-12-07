import 'dart:io';

import 'package:flutter/foundation.dart' show kReleaseMode;
import 'package:path_provider/path_provider.dart';

import 'package:growcrafter_academy/data/logging/file_app_logger.dart';
import 'package:growcrafter_academy/data/logging/log_redactor.dart';

/// Creates the production logger below the application support directory.
Future<FileAppLogger> createAppLogger({
  bool releaseMode = kReleaseMode,
  LogRedactor redactor = redactSensitiveData,
}) async {
  final supportDirectory = await getApplicationSupportDirectory();
  final logDirectory = Directory(
    supportDirectory.path + Platform.pathSeparator + 'logs',
  );
  return FileAppLogger(
    logDirectory: logDirectory,
    releaseMode: releaseMode,
    redactor: redactor,
  );
}

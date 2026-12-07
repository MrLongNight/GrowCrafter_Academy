import 'package:flutter/foundation.dart' show kReleaseMode;
import 'package:material_ui/material_ui.dart'
    show WidgetsFlutterBinding, runApp;

import 'package:growcrafter_academy/app/global_error_handlers.dart';
import 'package:growcrafter_academy/app/my_app.dart';
import 'package:growcrafter_academy/core/services/app_logger.dart';
import 'package:growcrafter_academy/data/logging/create_app_logger.dart';
import 'package:growcrafter_academy/data/logging/memory_app_logger.dart';

export 'package:growcrafter_academy/app/my_app.dart' show MyApp;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  late final AppLogger logger;
  try {
    logger = await createAppLogger();
  } on Object catch (error, stackTrace) {
    logger = MemoryAppLogger(releaseMode: kReleaseMode);
    logger.error(
      'File logger initialization failed; using in-memory logging',
      tag: 'bootstrap',
      error: error,
      stackTrace: stackTrace,
    );
  }

  registerGlobalErrorHandlers(logger);
  logger.info('Application started', tag: 'bootstrap');
  runApp(const MyApp());
}

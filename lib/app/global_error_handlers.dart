import 'dart:ui' show PlatformDispatcher;

import 'package:flutter/foundation.dart'
    show FlutterError, FlutterExceptionHandler, VoidCallback;
import 'package:growcrafter_academy/core/services/app_logger.dart';

/// Sends uncaught Flutter framework and asynchronous platform errors to
/// [logger].
///
/// The returned callback restores the previous handlers when disposed.
VoidCallback registerGlobalErrorHandlers(AppLogger logger) {
  final previousFlutterHandler = FlutterError.onError;
  final previousPlatformHandler = PlatformDispatcher.instance.onError;

  late final FlutterExceptionHandler flutterHandler;
  flutterHandler = (details) {
    logger.error(
      'Uncaught Flutter framework error',
      tag: 'flutter',
      error: details.exception,
      stackTrace: details.stack,
    );
    previousFlutterHandler?.call(details);
  };

  late final bool Function(Object, StackTrace) platformHandler;
  platformHandler = (error, stackTrace) {
    logger.error(
      'Uncaught asynchronous platform error',
      tag: 'platform',
      error: error,
      stackTrace: stackTrace,
    );
    previousPlatformHandler?.call(error, stackTrace);
    return true;
  };

  FlutterError.onError = flutterHandler;
  PlatformDispatcher.instance.onError = platformHandler;

  return () {
    if (identical(FlutterError.onError, flutterHandler)) {
      FlutterError.onError = previousFlutterHandler;
    }
    if (identical(PlatformDispatcher.instance.onError, platformHandler)) {
      PlatformDispatcher.instance.onError = previousPlatformHandler;
    }
  };
}

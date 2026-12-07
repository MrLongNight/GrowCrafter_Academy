import 'dart:ui' show PlatformDispatcher;

import 'package:flutter/foundation.dart'
    show FlutterError, FlutterErrorDetails, FlutterExceptionHandler;
import 'package:growcrafter_academy/core/services/app_logger.dart';

/// Installs and can later restore the application's global error handlers.
class GlobalErrorHandlerRegistration {
  GlobalErrorHandlerRegistration._({
    required FlutterExceptionHandler? previousFlutterHandler,
    required bool Function(Object, StackTrace)? previousPlatformHandler,
    required FlutterExceptionHandler flutterHandler,
    required bool Function(Object, StackTrace) platformHandler,
  }) : _previousFlutterHandler = previousFlutterHandler,
       _previousPlatformHandler = previousPlatformHandler,
       _flutterHandler = flutterHandler,
       _platformHandler = platformHandler;

  final FlutterExceptionHandler? _previousFlutterHandler;
  final bool Function(Object, StackTrace)? _previousPlatformHandler;
  final FlutterExceptionHandler _flutterHandler;
  final bool Function(Object, StackTrace) _platformHandler;

  /// Restores previous handlers, without overwriting a handler installed later.
  void dispose() {
    if (identical(FlutterError.onError, _flutterHandler)) {
      FlutterError.onError = _previousFlutterHandler;
    }
    if (identical(PlatformDispatcher.instance.onError, _platformHandler)) {
      PlatformDispatcher.instance.onError = _previousPlatformHandler;
    }
  }
}

/// Sends uncaught Flutter framework and asynchronous platform errors to [logger].
GlobalErrorHandlerRegistration registerGlobalErrorHandlers(AppLogger logger) {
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

  return GlobalErrorHandlerRegistration._(
    previousFlutterHandler: previousFlutterHandler,
    previousPlatformHandler: previousPlatformHandler,
    flutterHandler: flutterHandler,
    platformHandler: platformHandler,
  );
}

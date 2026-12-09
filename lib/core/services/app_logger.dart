// coverage: declaration-only
/// Platform-independent logging contract for application and game services.
abstract interface class AppLogger {
  /// Records a diagnostic message.
  void debug(
    String message, {
    required String tag,
    Object? error,
    StackTrace? stackTrace,
  });

  /// Records an informational message.
  void info(
    String message, {
    required String tag,
    Object? error,
    StackTrace? stackTrace,
  });

  /// Records a warning.
  void warning(
    String message, {
    required String tag,
    Object? error,
    StackTrace? stackTrace,
  });

  /// Records an error.
  void error(
    String message, {
    required String tag,
    Object? error,
    StackTrace? stackTrace,
  });
}

import 'package:flutter/services.dart';

/// Platform boundary for device orientation and system UI settings.
abstract interface class AppOrientationPlatform {
  /// Applies the allowed device orientations.
  Future<void> setPreferredOrientations(
    List<DeviceOrientation> orientations,
  );

  /// Applies the requested system UI mode.
  Future<void> setSystemUiMode(SystemUiMode mode);
}

/// Production implementation backed by Flutter's system chrome API.
final class SystemChromeOrientationPlatform
    implements AppOrientationPlatform {
  /// Creates the platform adapter.
  const SystemChromeOrientationPlatform();

  @override
  Future<void> setPreferredOrientations(
    List<DeviceOrientation> orientations,
  ) => SystemChrome.setPreferredOrientations(orientations);

  @override
  Future<void> setSystemUiMode(SystemUiMode mode) =>
      SystemChrome.setEnabledSystemUIMode(mode);
}

/// Enforces the game landscape lock with a dedicated written eBook exception.
final class AppOrientationController {
  /// Creates an orientation controller with an injectable platform adapter.
  AppOrientationController({AppOrientationPlatform? platform})
    : _platform = platform ?? const SystemChromeOrientationPlatform();

  final AppOrientationPlatform _platform;

  /// Locks the game to landscape and hides system chrome.
  Future<void> lockLandscapeFullscreen() async {
    await _platform.setPreferredOrientations(
      const [DeviceOrientation.landscapeLeft, DeviceOrientation.landscapeRight],
    );
    await _platform.setSystemUiMode(SystemUiMode.immersiveSticky);
  }

  /// Allows portrait only while a written eBook page is being read.
  Future<void> allowPortraitForEbook() async {
    await _platform.setPreferredOrientations(
      const [
        DeviceOrientation.portraitUp,
        DeviceOrientation.landscapeLeft,
        DeviceOrientation.landscapeRight,
      ],
    );
    await _platform.setSystemUiMode(SystemUiMode.immersiveSticky);
  }

  /// Restores the game-wide landscape lock after leaving the eBook reader.
  Future<void> restoreLandscapeAfterEbook() =>
      lockLandscapeFullscreen();
}

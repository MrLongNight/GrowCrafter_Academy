import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/app/orientation_controller.dart';

final class _FakeOrientationPlatform implements AppOrientationPlatform {
  List<DeviceOrientation>? orientations;
  SystemUiMode? mode;

  @override
  Future<void> setPreferredOrientations(
    List<DeviceOrientation> value,
  ) async {
    orientations = List<DeviceOrientation>.from(value);
  }

  @override
  Future<void> setSystemUiMode(SystemUiMode value) async {
    mode = value;
  }
}

void main() {
  test('locks the app to immersive landscape', () async {
    final platform = _FakeOrientationPlatform();
    final controller = AppOrientationController(platform: platform);

    await controller.lockLandscapeFullscreen();

    expect(platform.orientations, [
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    expect(platform.mode, SystemUiMode.immersiveSticky);
  });

  test('allows portrait for the written eBook reading view', () async {
    final platform = _FakeOrientationPlatform();
    final controller = AppOrientationController(platform: platform);

    await controller.allowPortraitForEbook();

    expect(platform.orientations, [
      DeviceOrientation.portraitUp,
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    expect(platform.mode, SystemUiMode.immersiveSticky);
  });

  test('restores landscape after leaving the eBook view', () async {
    final platform = _FakeOrientationPlatform();
    final controller = AppOrientationController(platform: platform);

    await controller.allowPortraitForEbook();
    await controller.restoreLandscapeAfterEbook();

    expect(platform.orientations, [
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
  });
}

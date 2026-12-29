import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/game/asset_registry.dart';

void main() {
  test('keeps display sizes as written by the importer', () {
    // promote_scene_to_runtime.py already applies the camera zoom.
    final entry = AssetManifestEntry.fromJson({
      'file': 'game_assets/runtime/scenes/S01_growshop/l2_dynamic/a.webp',
      'displayWidthPx': 100,
    });
    expect(entry.displayWidthPx, 100);
  });
}

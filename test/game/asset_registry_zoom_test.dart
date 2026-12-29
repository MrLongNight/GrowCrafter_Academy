import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/game/asset_registry.dart';

void main() {
  double? widthFor(String path) => AssetManifestEntry.fromJson({
    'file': 'game_assets/runtime/scenes/$path',
    'displayWidthPx': 100,
  }).displayWidthPx;

  test('zooms only S01 interior sprites', () {
    const zoomed = 100 * AssetManifestEntry.s01InteriorZoom;
    expect(widthFor('S01_growshop/l2_dynamic/a.webp'), zoomed);
    expect(widthFor('S01_growshop/l3_occlusion/a.webp'), zoomed);
    expect(widthFor('S01_growshop/l0_behind/a.webp'), 100);
    expect(widthFor('S02_seedshop/l2_dynamic/a.webp'), 100);
  });
}

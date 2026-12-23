import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/game/character/glb_character_model.dart';
import 'package:growcrafter_academy/game/character/modular_3d_character_sprite.dart';

class _CountingBundle extends CachingAssetBundle {
  _CountingBundle({this.failures = 0});

  int failures;
  int loads = 0;

  @override
  Future<ByteData> load(String key) async {
    loads++;
    if (failures > 0) {
      failures--;
      throw StateError('asset unavailable');
    }
    return ByteData.sublistView(await File(key).readAsBytes());
  }
}

void main() {
  setUp(GlbCharacterModel.clearCacheForTesting);
  tearDown(GlbCharacterModel.clearCacheForTesting);

  test('parallel and later loads read the asset once', () async {
    final bundle = _CountingBundle();
    final models = await Future.wait([
      GlbCharacterModel.load(bundle: bundle),
      GlbCharacterModel.load(bundle: bundle),
    ]);
    final later = await GlbCharacterModel.load(bundle: bundle);

    expect(bundle.loads, 1);
    expect(identical(models[0], models[1]), isTrue);
    expect(identical(models[0], later), isTrue);
  });

  test('a failed load is removed from the cache', () async {
    final bundle = _CountingBundle(failures: 1);

    await expectLater(
      GlbCharacterModel.load(bundle: bundle),
      throwsStateError,
    );
    final model = await GlbCharacterModel.load(bundle: bundle);

    expect(model.primitives, isNotEmpty);
    expect(bundle.loads, 2);
  });

  test('cel shading follows the triangle normal', () {
    const origin = GlbPosition(0, 0, 0);
    const x = GlbPosition(1, 0, 0);
    const y = GlbPosition(0, 1, 0);
    const z = GlbPosition(0, 0, 1);

    // Front faces are lit regardless of winding.
    expect(isCelLit(origin, x, y), isTrue);
    expect(isCelLit(origin, y, x), isTrue);
    // The key light comes from the left, so right-facing sides are shaded.
    expect(isCelLit(origin, y, z), isFalse);
    expect(isCelLit(origin, z, y), isTrue);
  });
}

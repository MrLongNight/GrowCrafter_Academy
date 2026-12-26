import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/game/character/character_wardrobe_models.dart';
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

    await expectLater(GlbCharacterModel.load(bundle: bundle), throwsStateError);
    final model = await GlbCharacterModel.load(bundle: bundle);

    expect(model.primitives, isNotEmpty);
    expect(bundle.loads, 2);
  });

  test('welds split vertices when finding mesh boundary edges', () {
    const positions = [
      GlbPosition(0, 0, 0),
      GlbPosition(1, 0, 0),
      GlbPosition(1, 1, 0),
      // The second triangle repeats the shared diagonal endpoints.
      GlbPosition(0, 0, 0),
      GlbPosition(1, 1, 0),
      GlbPosition(0, 1, 0),
    ];

    final edges = GlbCharacterModel.boundaryEdgesForTesting(positions, const [
      0,
      1,
      2,
      3,
      4,
      5,
    ]);

    expect(edges, hasLength(8));
    final edgePairs = [
      for (var index = 0; index < edges.length; index += 2)
        '${edges[index]}-${edges[index + 1]}',
    ];
    expect(edgePairs, isNot(contains('0-2')));
    expect(edgePairs, isNot(contains('3-4')));
  });

  test('aligns the lowest character vertex with the shadow baseline', () {
    const lowestProjectedY = 164.5;
    const fitScale = 1.25;

    final offset = characterGroundOffsetY(
      maxY: lowestProjectedY,
      fitScale: fitScale,
    );

    expect(lowestProjectedY * fitScale + offset, 207);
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

  test('welds coincident vertices for smooth Ligne-Claire cel shading', () {
    const positions = [
      GlbPosition(0, 0, 0),
      GlbPosition(1, 0, 0),
      GlbPosition(0, 0, 0.00001),
      GlbPosition(0, 1, 0),
    ];

    final (weldedIds, weldedCount) = GlbCharacterModel.weldVerticesForTesting(
      positions,
    );

    expect(weldedIds, hasLength(4));
    expect(weldedCount, 3);
    expect(weldedIds[0], weldedIds[2]);
    expect(weldedIds[0], isNot(weldedIds[1]));
  });

  test(
    'shows comic face overlay from front through profile and hides behind',
    () {
      expect(isComicFaceVisible(0), isTrue);
      expect(isComicFaceVisible(35), isTrue);
      expect(isComicFaceVisible(90), isTrue);
      expect(isComicFaceVisible(-90), isTrue);
      expect(isComicFaceVisible(150), isFalse);
      expect(isComicFaceVisible(180), isFalse);
    },
  );

  test(
    'reads TEXCOORD_0 garment UVs matching primitive vertex counts',
    () async {
      final model = await GlbCharacterModel.load(bundle: _CountingBundle());
      final topPrimitives = model.primitives.where(
        (primitive) => primitive.wardrobeSlot == 'top',
      );

      expect(topPrimitives, isNotEmpty);
      expect(
        topPrimitives.any(
          (primitive) =>
              primitive.uvs.isNotEmpty &&
              primitive.uvs.length == primitive.positions.length,
        ),
        isTrue,
      );
    },
  );

  test('round-trips facialHair in CharacterAppearanceProfile JSON', () {
    const profile = CharacterAppearanceProfile(
      facialHair: CharacterFacialHair.stubble,
    );
    final restored = CharacterAppearanceProfile.fromJson(profile.toJson());
    final legacy = CharacterAppearanceProfile.fromJson(const {
      'bodyType': 'female',
    });

    expect(restored.facialHair, CharacterFacialHair.stubble);
    expect(legacy.facialHair, CharacterFacialHair.none);
  });

  test('maps animations onto all four Ligne-Claire facial expressions', () {
    expect(comicExpressionForAction('idle'), ComicFaceExpression.friendly);
    expect(comicExpressionForAction('inspect'), ComicFaceExpression.focused);
    expect(
      comicExpressionForAction('jump_loop'),
      ComicFaceExpression.surprised,
    );
    expect(comicExpressionForAction('celebrate'), ComicFaceExpression.grin);
  });
}

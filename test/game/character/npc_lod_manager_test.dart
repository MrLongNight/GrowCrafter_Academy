import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/game/character/npc_lod_manager.dart';

void main() {
  group('NpcLodManager', () {
    test('selects no more than three visible NPCs deterministically', () {
      final manager = NpcLodManager<String>();
      final selected = manager.updateFrame(1, const [
        NpcLodCandidate(id: 'far', distanceSquared: 90),
        NpcLodCandidate(id: 'near', distanceSquared: 1),
        NpcLodCandidate(id: 'hidden', distanceSquared: 0, visible: false),
        NpcLodCandidate(id: 'priority', distanceSquared: 80, priority: 2),
        NpcLodCandidate(id: 'middle', distanceSquared: 9),
      ]);
      expect(selected, ['priority', 'near', 'middle']);
      expect(selected, hasLength(3));
    });

    test('memoizes the selection for repeated builds in one frame', () {
      final manager = NpcLodManager<String>();
      final first = manager.updateFrame(7, const [
        NpcLodCandidate(id: 'npc', distanceSquared: 2),
      ]);
      final second = manager.updateFrame(7, const [
        NpcLodCandidate(id: 'other', distanceSquared: 0),
      ]);
      expect(identical(first, second), isTrue);
      expect(second, ['npc']);
    });

    test('reuses active models and disposes models after LOD eviction', () {
      final disposed = <String>[];
      final manager = NpcLodManager<String>(disposeModel: disposed.add);
      manager.updateFrame(1, const [
        NpcLodCandidate(id: 'a', distanceSquared: 1),
      ]);
      var creations = 0;
      String create() {
        creations++;
        return 'model-' + creations.toString();
      }

      expect(manager.modelFor('a', create), 'model-1');
      expect(manager.modelFor('a', create), 'model-1');
      expect(creations, 1);
      manager.updateFrame(2, const [
        NpcLodCandidate(id: 'b', distanceSquared: 1),
      ]);
      expect(disposed, ['model-1']);
      expect(manager.modelFor('b', create), 'model-2');
    });

    test('rejects inactive allocation and clear disposes remaining cache', () {
      final disposed = <String>[];
      final manager = NpcLodManager<String>(disposeModel: disposed.add);
      manager.updateFrame(1, const [
        NpcLodCandidate(id: 'active', distanceSquared: 1),
      ]);
      expect(
        () => manager.modelFor('inactive', () => 'unused'),
        throwsStateError,
      );
      manager.modelFor('active', () => 'model');
      manager.clear();
      manager.clear();
      expect(disposed, ['model']);
      expect(
        () => manager.modelFor('active', () => 'unused'),
        throwsStateError,
      );
    });

    test('ignores invalid distances and empty identifiers', () {
      final manager = NpcLodManager<String>();
      final selected = manager.updateFrame(1, [
        const NpcLodCandidate(id: '', distanceSquared: 0),
        const NpcLodCandidate(id: 'negative', distanceSquared: -1),
        NpcLodCandidate(id: 'infinite', distanceSquared: double.infinity),
        const NpcLodCandidate(id: 'valid', distanceSquared: 3),
      ]);
      expect(selected, ['valid']);
    });
  });
}

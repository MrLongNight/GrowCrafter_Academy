/// Deterministic per-scene level-of-detail selection and model cache for NPCs.
///
/// A scene can expose at most [maxActiveNpcs] NPCs to its renderer. Models for
/// inactive NPCs are evicted so cached model resources never exceed that same
/// bound. Selection is memoized by frame ID to avoid re-sorting during rebuilds.
class NpcLodCandidate {
  const NpcLodCandidate({
    required this.id,
    required this.distanceSquared,
    this.priority = 0,
    this.visible = true,
  });

  final String id;
  final double distanceSquared;
  final int priority;
  final bool visible;
}

class NpcLodManager<T extends Object> {
  NpcLodManager({this.maxActiveNpcs = 3, void Function(T model)? disposeModel})
    : assert(maxActiveNpcs > 0),
      _disposeModel = disposeModel ?? _discardModel;

  static const int sceneNpcLimit = 3;

  final int maxActiveNpcs;
  final void Function(T model) _disposeModel;
  final Map<String, T> _models = <String, T>{};
  int? _cachedFrame;
  List<String> _cachedSelection = const <String>[];
  Set<String> _activeIds = const <String>{};

  static void _discardModel<T>(T _) {}

  /// Selects visible NPCs by priority, then nearest distance, then stable ID.
  ///
  /// Repeated calls for the same frame return the exact cached selection.
  List<String> updateFrame(
    int frameId,
    Iterable<NpcLodCandidate> candidates,
  ) {
    if (_cachedFrame == frameId) return _cachedSelection;

    final unique = <String, NpcLodCandidate>{};
    for (final candidate in candidates) {
      if (!candidate.visible ||
          candidate.id.isEmpty ||
          !candidate.distanceSquared.isFinite ||
          candidate.distanceSquared < 0) {
        continue;
      }
      final previous = unique[candidate.id];
      if (previous == null ||
          candidate.priority > previous.priority ||
          (candidate.priority == previous.priority &&
              candidate.distanceSquared < previous.distanceSquared)) {
        unique[candidate.id] = candidate;
      }
    }

    final ranked = unique.values.toList()
      ..sort((a, b) {
        final priority = b.priority.compareTo(a.priority);
        if (priority != 0) return priority;
        final distance = a.distanceSquared.compareTo(b.distanceSquared);
        return distance != 0 ? distance : a.id.compareTo(b.id);
      });

    _cachedFrame = frameId;
    _cachedSelection = List<String>.unmodifiable(
      ranked.take(maxActiveNpcs).map((candidate) => candidate.id),
    );
    _activeIds = _cachedSelection.toSet();
    _evictInactiveModels();
    return _cachedSelection;
  }

  /// Returns a cached model or creates it once for an active NPC.
  ///
  /// Inactive IDs cannot allocate resources. If all cache slots are occupied
  /// by active NPCs, the request fails rather than exceeding the scene budget.
  T modelFor(String npcId, T Function() create) {
    if (!_activeIds.contains(npcId)) {
      throw StateError('NPC "$npcId" is not active in the current frame.');
    }
    final cached = _models.remove(npcId);
    if (cached != null) {
      _models[npcId] = cached;
      return cached;
    }
    if (_models.length >= maxActiveNpcs) {
      throw StateError('NPC model cache is at its configured capacity.');
    }
    final model = create();
    _models[npcId] = model;
    return model;
  }

  /// Disposes all cached models. Safe to call repeatedly.
  void clear() {
    for (final model in _models.values) {
      _disposeModel(model);
    }
    _models.clear();
    _activeIds = const <String>{};
    _cachedSelection = const <String>[];
    _cachedFrame = null;
  }

  void _evictInactiveModels() {
    final inactive = _models.keys
        .where((id) => !_activeIds.contains(id))
        .toList(growable: false);
    for (final id in inactive) {
      final model = _models.remove(id);
      if (model != null) _disposeModel(model);
    }
  }
}

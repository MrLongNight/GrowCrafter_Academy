# Savegame-Schema

## Version 2

The persisted save is a UTF-8 JSON object. Timestamps are ISO-8601 UTC strings.
The current schema version is `2`; unsupported future versions are rejected
rather than silently rewritten.

| Field | Type | Purpose |
|---|---|---|
| `schemaVersion` | integer | Migration version |
| `createdAtUtc`, `lastSeenUtc` | string | UTC lifecycle timestamps |
| `rng` | object | Complete versioned PCG32 state from `SeededRng` |
| `settings` | object | Language, exam preference, permanent time factor, reminder interval |
| `player` | object | Appearance and selected job |
| `wallet` | object | Coin balance |
| `inventory` | array | Purchased equipment and consumables |
| `unlocks` | object | Course progress and unlocked categories |
| `room` | object | Tent, equipment placement and three plant slots |
| `plants` | array | Plant records |
| `harvests` | array | Harvest, drying and curing records |
| `journal` | array | Grow journal records |
| `progress` | object | Prepared XP/progression fields; starts with `xp: 0` |

Domain sections are JSON-compatible immutable snapshots at this stage. Their
dedicated domain models are introduced by the corresponding later MVP tasks.
Unknown optional fields are tolerated during loading. Known fields with invalid
types, invalid timestamps or an invalid RNG state fail with `FormatException`.

## Migration history

- **v1 → v2:** Adds the `progress` object with `xp: 0` when absent and updates
  `schemaVersion` to `2`. Existing and unknown fields are preserved.
- A frozen v1 example is stored at `test/fixtures/save/v1.json` and covered by
  `GameState` migration tests.

## Immutability

The in-memory snapshot deeply freezes maps and lists. `toJson()` returns fresh,
mutable JSON collections so serialization callers cannot mutate the snapshot.

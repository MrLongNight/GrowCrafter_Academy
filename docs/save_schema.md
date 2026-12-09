# Savegame-Schema

## Version 2

The persisted save is a UTF-8 JSON envelope containing `formatVersion`, a
32-bit FNV-1a `checksum`, and the complete state in `payload`. The checksum is
for accidental-corruption detection, not cryptographic authenticity. Timestamps
inside the payload are ISO-8601 UTC strings. The current schema version is `2`;
unsupported future versions are rejected rather than silently rewritten.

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

## File envelope\n\n`SaveRepository` writes a temporary file and flushes it before replacing the active save. The previous valid file is retained as `save.json.bak`. Loading validates the checksum and state schema; if the active file is invalid or missing after an interrupted rename, the repository attempts recovery from the backup and emits `SaveRecovered`. Export copies the validated persisted envelope; import accepts either the envelope or a raw state JSON object and validates it before saving.\n\n## Migration history

- **v1 → v2:** Adds the `progress` object with `xp: 0` when absent and updates
  `schemaVersion` to `2`. Existing and unknown fields are preserved.
- A frozen v1 example is stored at `test/fixtures/save/v1.json` and covered by
  `GameState` migration tests.

## Immutability

The in-memory snapshot deeply freezes maps and lists. `toJson()` returns fresh,
mutable JSON collections so serialization callers cannot mutate the snapshot.


## Android Auto Backup

Android Auto Backup includes `files/saves/` (primary save and `.bak`) and `files/logs/` (active and rotated logs). The temporary save `files/saves/save.json.tmp` is excluded. Android cache, code-cache and no-backup locations are excluded by the platform. Both cloud backup and device-to-device transfer use the Android 12+ extraction rules; Android 11 and lower use the legacy full-backup rules.

After startup, call `SaveRepository.loadAndValidate(nowUtc: clock.nowUtc)`. The validator compares timestamps in UTC with a five-minute future-skew tolerance and emits typed `SaveRestoreWarning` events for future or internally inconsistent timestamps. A time-zone change alone is harmless because UTC is stored. The app deliberately stores no device identifier; a device change cannot be positively identified without adding tracking data, so only timestamp anomalies are flagged. The current serialized save is logged in bytes and tested against Android's 25 MiB per-app backup quota.

# Savegame-Schema

## Version 10

The persisted save is a UTF-8 JSON envelope containing `formatVersion`, a
32-bit FNV-1a `checksum`, and the complete state in `payload`. The checksum is
for accidental-corruption detection, not cryptographic authenticity. Timestamps
inside the payload are ISO-8601 UTC strings. The current schema version is `10`;
unsupported future versions are rejected rather than silently rewritten.

| Field | Type | Purpose |
|---|---|---|
| `schemaVersion` | integer | Migration version |
| `createdAtUtc`, `lastSeenUtc` | string | UTC lifecycle timestamps |
| `sim` | object | `nowUtc` UTC simulation instant and `accumulatorMicros` below one fixed simulation step |
| `time` | `TimeState` object | `permanentFactor` (`x1` or `x2`; new saves default to `x1`) and optional single `activeBoost` |
| `time.activeBoost` | object or null | Boost factor and inclusive-start/exclusive-end UTC timestamps |
| `rng` | object | Complete versioned PCG32 state from `SeededRng` |
| `settings` | `GameSettings` object | Language, exam preference, reminder interval, optional 18+ confirmation timestamp and legal-notice acknowledgement timestamp |
| `player` | `PlayerState` object | Appearance and selected job; optional `characterId` is retained as forward-compatible player metadata (MVP value: `mvp_grower`) |
| `wallet` | `Wallet` object | Coin balance and ordered transaction ledger |
| `inventory` | array | Purchased equipment and consumables |
| `unlocks` | `UnlockState` object | Legacy course progress and unlocked categories; retained separately for backward compatibility |
| `academy` | `AcademyProgressState` object | Versioned `AcademySkillTree` progression namespace: completed units/stages/seminars, understood section keys, unlocked categories and Grow Mode unlock state |
| `smartMonitor` | `SmartMonitorConfig` object | Hardware-backed alarm rules, per-channel thresholds/cooldowns, UTC quiet hours and optional manual tent-check reminder |
| `room` | `RoomState` object | Tent, typed equipment setup, baseline room environment and three plant slots |
| `plants` | array of `PlantState` | Typed plant records with phenotype, growth phase, physiology, substrate preset, occupied slot and care statistics |
| `harvests` | array | Harvest, drying and curing records |
| `journal` | array | Grow journal records |
| `progress` | object | Prepared XP/progression fields; starts with `xp: 0` |

`sim.accumulatorMicros` is non-negative and smaller than one simulation tick
(currently one minute). `sim.nowUtc` advances only when a complete fixed
simulation tick is consumed. The pair is persisted so a partial tick survives
app shutdown and produces the same result after loading.

The effective speed factor is the maximum of the permanent factor and the
single active boost factor. A boost is serialized with `factor`,
`startsAtUtc`, and `endsAtUtc`; its start is inclusive and its end is
exclusive. Catch-up uses the saved time settings and clears the active boost
when its end is reached, while preserving the permanent factor.

Settings, player, wallet, unlock, room, time, equipment, room environment and plant sections are represented in memory by immutable `GameSettings`, `PlayerState`, `Wallet` (coin balance and typed ledger), `UnlockState`, `AcademyProgressState`, `RoomState`, `TimeState`, `EquipmentSetup`, `RoomEnvironment` and `PlantState` models. Each model validates its known fields, offers `copyWith`, and preserves unrecognized optional JSON fields for forward compatibility. `PlantState.substrateType` is either `light` or `preFertilized`; `slotIndex` is null only for manually constructed records or legacy overflow records beyond the three room slots. Inventory entries use `itemId`, positive `quantity` and optional non-negative measured `remainingUnits`. Harvest, journal, progress, RNG and simulation records remain deeply immutable JSON-compatible values until their owning feature tasks define their schemas. Known fields with invalid types, invalid timestamps, invalid balances, invalid ledger entries, unsupported languages or an invalid RNG state fail with `FormatException`. Ledger entries persist `atUtc`, direction, reason, positive amount and balance after the transaction. The first ledger entry may follow the initial 500-coin balance; thereafter each new entry records its resulting balance. Unknown entry metadata is retained.

### Settings acceptance, audio & reminder fields

| Field | Type | Purpose |
|---|---|---|
| `settings.ageConfirmedAtUtc` | string or null | UTC timestamp of the player's explicit confirmation that they are at least 18. No birth date or numeric age is collected or persisted. |
| `settings.legalNoticeAcceptedAtUtc` | string or null | UTC timestamp when the player acknowledged the legal learning-game notice. |
| `settings.musicVolume` | number (`0.0..1.0`) | Optional background-music volume; defaults to `0.6` when omitted in legacy v9 saves. |
| `settings.sfxVolume` | number (`0.0..1.0`) | Optional UI/interaction sound-effects volume; defaults to `0.8` when omitted in legacy v9 saves. |
| `settings.remindersEnabled` | boolean | Optional opt-in local reminder flag; defaults to `false` (off) when omitted. |

Acceptance timestamps are optional ISO-8601 UTC strings; missing or null values mean that the corresponding confirmation has not been recorded, while malformed non-null values or out-of-range volumes fail settings validation.

### Academy progression namespace (schema v9; retained in v10)

The `academy` object is isolated from the legacy `unlocks` object so the new `AcademySkillTree` identities do not reinterpret or overwrite historical course progress. It contains:

- `completedUnitIds`: completed skill-tree unit IDs.
- `completedStageIds`: completed stage IDs.
- `completedSeminarIds`: completed seminar IDs.
- `understoodSectionKeys`: explicitly confirmed section keys (`unitId::sectionId`).
- `unlockedCategories`: accumulated skill-tree unlock category IDs.
- `growModeUnlocked`: whether Grow Mode has been unlocked.

The v8→v9 migration initializes a missing `academy` object with empty collections and `growModeUnlocked: false`; existing `unlocks`, `completedPartKeys` and other fields are preserved. Unknown optional fields in `academy` are retained by the model for forward compatibility.

## File envelope

`SaveRepository` writes a temporary file and flushes it before replacing the
active save. The previous valid file is retained as `save.json.bak`. Loading
validates the checksum and state schema; if the active file is invalid or
missing after an interrupted rename, the repository attempts recovery from the
backup and emits `SaveRecovered`. Export copies the validated persisted
envelope; import accepts either the envelope or a raw state JSON object and
validates it before saving.

### Smart Monitor configuration (schema v10)

The top-level `smartMonitor` object is parsed by `SmartMonitorConfig`. It contains `rules` (one entry per supported telemetry channel), `quietHoursStartHour` and `quietHoursEndHour` (UTC hours, defaults `22` and `7`), and optional `manualCheckReminderHours`. Each rule stores `channel`, `enabled`, optional `minThreshold` / `maxThreshold`, and `cooldownMinutes` (default `30`). The v9→v10 migration initializes an empty configuration with those defaults when the field is absent; malformed non-object values are rejected. Remote readings and alerts are only meaningful for telemetry channels supported by equipment installed in the room.

The optional `player.characterId` is forward-compatible metadata carried by `PlayerState.additionalFields`; the first-run character flow writes `mvp_grower`. It is not a separate required schema field and older saves without it remain valid.

## Migration history

- **v1 → v2:** Adds the `progress` object with `xp: 0` when absent and updates
  `schemaVersion` to `2`. Existing and unknown fields are preserved.
- **v2 → v3:** Moves `settings.permanentSpeedFactor` into
  `time.permanentFactor` (defaults to `x1` only when the legacy field is absent), initializes `time.activeBoost` to null, and
  initializes `sim.nowUtc` from `lastSeenUtc` with
  `sim.accumulatorMicros: 0`. Existing and unknown fields are preserved.
- **v3 → v4:** Converts plant JSON records into typed `PlantState` records, wraps legacy room equipment entries in typed `EquipmentItemState` values, and adds a baseline `RoomEnvironment` (22 °C / 55 % relative humidity). Existing plant fields are preserved; missing fields receive explicit migration defaults.
- **v4 → v5:** Adds `substrateType` to each plant record. Existing saves default to `light`; new plants may persist `preFertilized`. Unknown plant fields remain preserved.
- **v5 → v6:** Adds `slotIndex` and `careStats.stageStartedAtSeconds` to each plant record. The first three legacy plants receive their stable list index as their slot; any excess legacy records remain unassigned (null) instead of receiving an invalid slot. All migrated plants use their saved age as the start of the current phase; new plants persist the explicitly selected slot and start the first phase at zero.
- **v6 → v7:** Adds `wallet.ledger: []` to legacy wallets without changing their coin balance. Existing unknown wallet fields are preserved; the initial starting balance is not represented as an income transaction.
- **v7 → v8:** Initializes a missing inventory as an empty list, preserves existing records and defines the inventory entry contract for new purchases.
- **v8 → v9:** Initializes the isolated `academy` progression namespace with empty completion/unlock collections and `growModeUnlocked: false` when absent; existing legacy unlock data and unknown fields are preserved.
- **v9 → v10:** Initializes `smartMonitor` with empty rules, UTC quiet hours (`22`–`7`) and no manual reminder when absent; existing monitor data and all unrelated fields are preserved. Invalid non-object monitor values are rejected. `player.characterId` remains optional forward-compatible metadata.
- Frozen legacy examples are stored in `test/fixtures/save/` and covered by sequential migration tests. The exact fixture-version coverage should be kept aligned with the test directory when migrations are added.

## Immutability

The in-memory snapshot and its domain models deeply freeze maps and lists. `copyWith()` creates updated immutable values without serializing and re-parsing the complete save. `toJson()` returns fresh, mutable JSON collections so serialization callers cannot mutate the snapshot.

## Android Auto Backup

Android Auto Backup includes `files/saves/` (primary save and `.bak`) and
`files/logs/` (active and rotated logs). The temporary save
`files/saves/save.json.tmp` is excluded. Android cache, code-cache and
no-backup locations are excluded by the platform. Both cloud backup and
device-to-device transfer use the Android 12+ extraction rules; Android 11
and lower use the legacy full-backup rules.

After startup, call `SaveRepository.loadAndValidate(nowUtc: clock.nowUtc)`.
The validator compares timestamps in UTC with a five-minute future-skew
tolerance and emits typed `SaveRestoreWarning` events for future or internally
inconsistent timestamps. A time-zone change alone is harmless because UTC is
stored. The app deliberately stores no device identifier; a device change
cannot be positively identified without adding tracking data, so only
timestamp anomalies are flagged. The current serialized save is logged in
bytes and tested against Android's 25 MiB per-app backup quota.

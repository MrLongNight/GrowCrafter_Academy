# M3 – Simulation implementation status

## M3.1 Genetics and phenotypes

- Fictional catalog with six release-approved varieties; catalog entries include review status and rationale.
- MVP selection excludes regular varieties and any pending/rejected entries.
- `StrainDef` validates catalog records and `StrainCatalog` enforces schema version 1 and unique IDs.
- `Phenotype.generate` uses the deterministic PCG stream and bounded per-trait variation.
- `SeedGermination` uses a deterministic condition-adjusted probability in the configured 85–95% range.
- Tests cover catalog validation, approved selection, reproducibility, variation bounds and germination outcomes.

## M3.2 Room and tent climate

- `RoomClimate` calculates a deterministic daily room cycle and an optional seasonal component from the saved room baseline.
- `TentClimate` combines room conditions, lamp heat, ventilation, filter resistance, circulation and plant transpiration.
- Climate constants and output bounds are centralized in `climate_config.dart`.
- Tests cover deterministic room conditions, lamp heat, ventilation effects, invalid inputs and output invariants.

## M3.3 Plant physiology

- Plant records now persist root health and a substrate pH placeholder with backward-compatible defaults.
- `PlantSimulation.advanceMinute` models deterministic age progression, water/nutrient consumption, growth, stress, root health, care-time tracking and typed stage/death events.
- Photoperiod varieties enter flowering after the short-day schedule is selected; auto varieties use an age-based transition.
- Tests cover deterministic steps, resource consumption, both flowering paths, root damage and invalid inputs.

## M3.4 Plant health and disease pressure

- Health rules classify death causes in a stable priority order.
- Stress accumulates from modeled water, nutrient, temperature, humidity and light mismatches; root health reacts to persistent excess moisture.
- Mold probability is deterministic through the persisted seeded RNG and only becomes non-zero for flowering plants under high humidity and poor air exchange.
- Typed death events are emitted on the transition to a fatal state, not repeatedly on subsequent steps.
- Tests cover risk prerequisites, probability bounds, death-cause precedence and deterministic mold outcomes.

## Remaining M3 work

- M3.3 Plant physiology and growth phase progression.
- M3.4 Plant health, stress, disease pressure and death causes.
- M3.5 Player actions and centralized legal constraints.
- M3.6 Deterministic diagnosis API and symptom ambiguity tests.

All values in the climate model are provisional game-balance parameters until the reference values in the requirements and decision records are reconciled and validated.

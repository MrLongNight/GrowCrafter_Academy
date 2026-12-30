# M3 – Simulation implementation status

## M3.1 Genetics and phenotypes

- Fictional catalog contains six approved MVP varieties: four feminized photoperiod and two autoflowering; regular varieties are modeled but excluded from MVP selection.
- Catalog validation checks schema version, identifiers, type, status and trait bounds; pending/rejected and regular varieties cannot be selected.
- Phenotype generation uses the labeled PCG fork pheno:<seedId>, so each seed has reproducible but independently varied traits.
- Germination probability is condition-adjusted from warmth and moisture and stays within the configured 85–95% range.
- Tests cover catalog shape, status filtering, reproducibility, distribution, invalid values and germination rates.

## M3.2 Room and tent climate

- Room climate uses the saved 22 °C / 55 % baseline, deterministic daily cycles and an optional seasonal component.
- Typed basic equipment models LED wattage/efficiency/distance, exhaust capacity, carbon-filter resistance, circulation, sensor offsets and light timers.
- Tent climate combines room conditions, lamp heat, ventilation, filtration, circulation and plant transpiration.
- Minute updates are smoothed toward the target without overshoot; current tent climate is persisted in room additional fields.
- Scenario tests cover daily cycles, lamp heat/off state, exhaust effects on temperature and humidity, sensor offsets, timer schedules, smoothing and bounds.
- External references and their differences from the project-defined phase ranges are recorded in `docs/architecture/DECISIONS.md`; the project requirements remain authoritative.

## M3.3 Plant physiology

- Plant records persist root health, substrate pH, substrate preset and occupied room slot.
- Save schema is v9. Sequential migrations v1→v2 through v8→v9 preserve legacy fields; v9 adds the isolated `academy` progression namespace.
- plant_config.dart centralizes growth durations, pot-size effects, substrate nutrient reserves, phase-specific climate targets, water/nutrient use, stress and growth coefficients.
- PlantSimulation advances one minute at a time; it handles seed germination, growth phases, photoperiod transitions, autoflower transitions, water/nutrient consumption, growth, root health and optimal-care time.
- The SimulationEngine advances typed plants, room/tent climate and the seeded RNG; foreground and offline catch-up share the configured engine.
- Tests cover phase progression, photoperiod/auto flowering, germination, five-day neglect, resource use, recovery, invariants, deterministic chunking and 24-hour isolate catch-up.

## M3.4 Plant health and disease pressure

- Stress accounts for underwatering, overwatering, nutrient deficiency/burn, temperature, humidity and light intensity.
- Root health responds to persistent waterlogging; death causes are classified in a stable priority order.
- Mold probability is deterministic and strain/phenotype dependent; it is non-zero only for flowering plants under high humidity and poor air exchange.
- PlantDied events include contributing factors and are emitted only on the transition to a fatal state.
- Tests cover risk prerequisites, probability bounds, death-cause precedence, five-day neglect, root rot and deterministic mold outcomes.

## M3.5 Player actions and legal constraints

- PlayerActions exposes watering, feeding, seed planting, harvesting, dead-plant removal, light scheduling, lamp height and fan controls.
- Actions return immutable ActionResult values with stable localization keys and typed failure reasons.
- Actions validate local job schedules, equipment, unlocked categories, inventory, slots, plant state and amount bounds.
- Action IDs are idempotent and journaled; duplicate submissions do not apply twice.
- Central CanG game limits use `legalStatusDate` 2026-12-10: 25 g public possession, 50 g at residence, 60 g criminal threshold and three living plants.

## M3.6 Diagnosis API

- Diagnosis.forPlant returns structured symptoms, confidence scores and optional learning links, never prose or a single assumed cause.
- Under- and over-watering intentionally share a droopy symptom to preserve diagnostic ambiguity.
- Tests cover healthy plants, ambiguous symptoms, nutrient/climate symptoms, mold-like symptoms, confidence ordering and immutability.

## M3.7 Balancing harness

- SimBalanceHarness is pure Dart and uses only core simulation modules.
- Six repeatable strategies run across 200 seeds: perfect care, solid care, neglect, overwatering, high humidity/low airflow and nutrient burn.
- The Markdown report includes completion, death rate, average duration, final health and optimal-care time.
- A separate manual workflow_dispatch workflow generates and uploads the report artifact; the existing unit-test workflow is unchanged.
- The five-seed, one-strategy deterministic mini test is part of the unit suite.
- Harness review found three measurement defects: dark periods were passed as `lightOn: true`, the `neglect` strategy shared the overwatering action, and living plants that had not reached `ripe` by the 150-day limit were counted as deaths. All three are corrected; the historical and first post-fix mortality rates are invalid for balance approval. A fresh 200-seed run is required.

## Validation state (updated 2026-12-16)

M3.1–M3.7 implementation is committed to `main`; this is an implementation statement, not final balancing approval. The 200-seed balance report was generated by [DEV · Simulation Balance QA, run 49681724939](https://github.com/MrLongNight/GrowCrafter_Academy/actions/runs/49681724939) on 2026-12-16 and is recorded in [`docs/quality/balance_report.md`](../quality/balance_report.md). The historical measured death rates (71.0% `perfect`, 70.5% `solid`) and the first post-fix run used an invalid mortality definition: alive plants unfinished at the 150-day limit were counted as deaths. These rates are not valid balance evidence. A new 200-seed run using the corrected mortality definition is required before coefficients can be approved.

The API 30/35 Android Backup/Restore run [48496508706](https://github.com/MrLongNight/GrowCrafter_Academy/actions/runs/48496508706) ended as `cancelled` on 2026-12-10 and does not prove a successful restore. The workflow `.github/workflows/dev-test-android-backup-restore.yml` must be dispatched again. The current successful/failed Quality CI state and a playtest must also be reviewed before M3 final acceptance. The 200-seed report is pending again after correcting the mortality definition; balance findings remain unresolved until the new run and playtest are reviewed.

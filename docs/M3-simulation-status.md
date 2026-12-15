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
- Save schema is v6 with frozen v3, v4 and v5 fixtures and sequential migrations.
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
- Central CanG game limits are dated 2026-12-07: 25 g public possession, 50 g at residence, 60 g criminal threshold and three living plants.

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

## Validation state (updated 2026-12-14)

M3.1–M3.7 implementation is committed to `main`; this is an implementation statement, not final balancing approval. The previous Quality run [48496509122](https://github.com/MrLongNight/GrowCrafter_Academy/actions/runs/48496509122) and Android APK run [48496508779](https://github.com/MrLongNight/GrowCrafter_Academy/actions/runs/48496508779) passed on 2026-12-10. The API 30/35 Android Backup/Restore run [48496508706](https://github.com/MrLongNight/GrowCrafter_Academy/actions/runs/48496508706) subsequently ended as `cancelled` on 2026-12-10; it did not provide a successful restore result. The workflow `.github/workflows/dev-test-android-backup-restore.yml` is present and must be dispatched again.

The 200-seed report is still pending in `docs/balance_report.md`; dispatch the manual workflow `.github/workflows/dev-qa-simulation-balance.yml` and review its artifact before approving simulation values. On 2026-12-14, the latest Quality Checks #65 failed at Dart formatting ([run 49413969979](https://github.com/MrLongNight/GrowCrafter_Academy/actions/runs/49413969979)); this is a repository-wide CI blocker, not evidence that the M3 simulation tests themselves failed. M3 final acceptance remains pending until the 200-seed report, a successful API 30/35 restore run, current green Quality CI and a playtest are reviewed. All climate and physiology values remain provisional until then.

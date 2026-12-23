# Simulation balance report

Generated deterministically by `tool/sim_balance.dart` in GitHub Actions workflow **[DEV · Simulation Balance QA](../../.github/workflows/dev-qa-simulation-balance.yml)** (Run [49681724939](https://github.com/MrLongNight/GrowCrafter_Academy/actions/runs/49681724939), 2026-12-16).

| Strategy | Seeds | Completed | Death rate | Avg. days | Avg. final health | Avg. optimal-care hours |
|---|---:|---:|---:|---:|---:|---:|
| perfect | 200 | 58 | 71.0% | 69.0 | 90.5 | 0.0 |
| solid | 200 | 59 | 70.5% | 69.0 | 88.5 | 121.7 |
| neglect | 200 | 0 | 100.0% | 0.0 | 0.0 | 0.0 |
| overwater | 200 | 0 | 100.0% | 0.0 | 0.0 | 0.0 |
| highHumidity | 200 | 0 | 100.0% | 0.0 | 0.0 | 0.0 |
| nutrientBurn | 200 | 0 | 100.0% | 0.0 | 0.0 | 0.0 |

> [!WARNING]
> **Balance-Befund (W0.4):** Sowohl `perfect` (71,0 % Todesrate, 58/200 abgeschlossen) als auch `solid` (70,5 % Todesrate, 59/200 abgeschlossen) weisen aktuell eine zu hohe Sterblichkeitsrate auf. Die Simulations-Koeffizienten bleiben daher vorläufig, bis ein gezielter Balance-Pass und Playtest in `docs/architecture/DECISIONS.md` bestätigt wurden.

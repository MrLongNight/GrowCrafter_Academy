# Simulation balance report

The historical report and the first corrected-harness run both counted every
plant that had not reached `ripe` by the 150-day simulation limit as a death.
The run on 2026-12-26 (workflow
[51903750164](https://github.com/MrLongNight/GrowCrafter_Academy/actions/runs/51903750164),
commit `ebb07c9b`) completed technically, but its reported 71.0% `perfect`
and 70.5% `solid` death rates are not valid mortality measurements: the
harness did not distinguish living unfinished plants from dead plants.

The harness now reports actual deaths separately from living unfinished
plants. A fresh 200-seed run is required before simulation balance can be
approved or coefficients can be changed.

## Measurement rules

- **Death rate:** plant health or root health reached zero.
- **Alive unfinished:** plant remained alive but had not reached `ripe`
  within the 150-day simulation limit.
- **Completed:** plant reached `ripe` while health and root health remained
  above zero.
- Average days are calculated only for completed plants.

The coefficients remain provisional until the new report is reviewed and
confirmed in `docs/architecture/DECISIONS.md`.

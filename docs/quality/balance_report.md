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

## Economy and first-grow budget audit

The MVP wallet starts with **500 coins** (startingCoins). Both shop paths
remain affordable, but they are separate catalogues and must not be mixed:

| Economy path | Starter setup | First seed | Balance after first grow purchase |
|---|---:|---:|---:|
| Runtime Growshop / Seedshop | 317 | 16 | 167 |
| Legacy local ShopCatalog | 457 (includes one seed pack) | included | 43 |

The runtime setup is sourced from starter_setup.json and validated against
growshop_catalog.json; its first playable seed is seed_t1_01 at 16 coins
for a three-seed pack. The combined first-grow spend is 333 coins, leaving
167. The legacy catalog.json path totals 457 coins and already includes
the 15-coin amber_drift_seed_pack, leaving 43. Both fit the 500-coin
starting balance; their item IDs and prices are intentionally not combined.

The default warehouse job pays **100 coins per completed weekday shift**
(09:00–17:00). That covers six 16-coin starter seed packs, with 4 coins left;
job-pay settlement is checkpointed and cannot pay the same interval twice.
Tier-1 seed prices range from 15 to 29 coins.

Harvesting is **not a coin income source** in the MVP. Harvest actions create a
pending harvest record; the follow-up report rewards quality feedback and
learning recommendations. This follows the product design that harvest value
is knowledge, collection and reputation rather than a sale price. One-time
achievement coin rewards are outside the current MVP economy loop.

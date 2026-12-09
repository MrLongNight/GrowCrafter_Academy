# Performance baselines

## Offline catch-up (K7)

- Maximum real-time catch-up window: 60 days.
- Maximum real-time chunk: 6 hours.
- Worker-isolate threshold: 1 hour of real elapsed time.
- Isolate input/output: JSON-compatible game-state snapshot and result payload.
- Inline fallback: yields after at most 5,000 completed one-minute simulation steps.
- Stress fixture: 60 real days with a 10x boost (600 simulated days).
- Acceptance target: the 60-day stress fixture completes in under 3 seconds on the GitHub Actions runner. Long catch-ups execute away from the UI isolate.

### GitHub Actions measurement

| Date | Runner / workflow | Scenario | Elapsed | Result |
|---|---|---|---:|---|
| 2026-12-09 | GitHub Actions / Flutter Quality Checks (run 48382698049) | 60 real days, 10x boost | 22 ms | Passed; worker-isolate stress test completed within the 3-second target |

The test prints the measured elapsed milliseconds into the Flutter Quality Checks job log. Replace the pending value only with a measurement from a completed successful run; do not infer it from local timing.

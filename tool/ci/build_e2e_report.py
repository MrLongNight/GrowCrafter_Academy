#!/usr/bin/env python3
"""Builds standardized agent-verify-feedback report.json from E2E logs."""

from __future__ import annotations

import json
import os
import sys
from pathlib import Path


def _read_exit_code() -> int:
    try:
        return int(os.environ.get("E2E_EXIT_CODE", "0"))
    except ValueError:
        # A malformed runner result must not prevent the feedback artifact.
        return 1


def main() -> int:
    out_dir = Path(os.environ.get("E2E_OUT_DIR", "build/android_e2e"))
    log_path = out_dir / "logs" / "test_output.log"
    backend = os.environ.get("E2E_BACKEND_USED", "gh_emulator")
    scenarios_filter = os.environ.get("E2E_SCENARIOS", "default_smoke")
    exit_code = _read_exit_code()

    results: list[dict[str, object]] = []
    if log_path.exists():
        for line in log_path.read_text(encoding="utf-8", errors="replace").splitlines():
            marker = "E2E_RESULT_JSON:"
            idx = line.find(marker)
            if idx == -1:
                continue
            raw = line[idx + len(marker) :].strip()
            try:
                result = json.loads(raw)
            except json.JSONDecodeError:
                continue
            if isinstance(result, dict):
                results.append(result)

    screenshots_root = out_dir / "screenshots"
    discovered_shots = (
        sorted(
            str(p.relative_to(out_dir))
            for p in screenshots_root.rglob("*.png")
            if p.is_file()
        )
        if screenshots_root.exists()
        else []
    )

    report = {
        "schemaVersion": 1,
        "status": "passed" if exit_code == 0 else "failed",
        "exitCode": exit_code,
        "backend": backend,
        "scenariosFilter": scenarios_filter,
        "scenarioCount": len(results),
        "scenarios": results,
        "screenshots": discovered_shots,
    }
    out_dir.mkdir(parents=True, exist_ok=True)
    report_path = out_dir / "report.json"
    report_path.write_text(json.dumps(report, indent=2) + "\n", encoding="utf-8")
    print(f"Wrote {report_path} ({report['status']}, {len(discovered_shots)} screenshots)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

#!/usr/bin/env python3
"""Central 1-click START/STOP controller for GrowCrafter Academy pipeline (ops/pipeline_control.json)."""

from __future__ import annotations

import argparse
import json
import sys
from datetime import datetime, timezone
from pathlib import Path
from typing import Any

CONTROL_REL_PATH = Path("ops/pipeline_control.json")
ALL_LANES = ("ENGINE", "WORLD", "CONTENT", "D3D")
VALID_STATUSES = ("RUNNING", "SLEEP", "PAUSED")
DEFAULT_SLEEP_MINUTES = 20


def _default_state() -> dict[str, Any]:
    return {
        "schemaVersion": 1,
        "status": "RUNNING",
        "lanes": {lane: True for lane in ALL_LANES},
        "watchdogAlerts": True,
        "sleepMinutes": DEFAULT_SLEEP_MINUTES,
        "updatedBy": "default",
        "updatedAt": "",
        "reason": "",
    }


def load_control(repo: Path) -> dict[str, Any]:
    """Load ops/pipeline_control.json; fall back safely to RUNNING when absent."""
    path = repo / CONTROL_REL_PATH
    if not path.is_file():
        return _default_state()
    try:
        data = json.loads(path.read_text(encoding="utf-8"))
        if isinstance(data, dict) and data.get("status") in VALID_STATUSES:
            lanes = data.get("lanes")
            if not isinstance(lanes, dict):
                data["lanes"] = {lane: True for lane in ALL_LANES}
            return data
    except (OSError, json.JSONDecodeError):
        pass
    return _default_state()


def get_pipeline_status(repo: Path) -> str:
    """Return the global pipeline status: RUNNING, SLEEP, or PAUSED."""
    return str(load_control(repo).get("status", "RUNNING"))


def is_pipeline_sleeping(repo: Path) -> bool:
    """Return True if the global pipeline is in SLEEP mode."""
    return get_pipeline_status(repo) == "SLEEP"


def is_pipeline_paused(repo: Path, lane: str | None = None) -> bool:
    """Return True if the global pipeline or the specified lane is paused or sleeping."""
    ctrl = load_control(repo)
    if ctrl.get("status") != "RUNNING":
        return True
    if lane:
        lane_key = lane.strip().upper()
        lanes = ctrl.get("lanes", {})
        if isinstance(lanes, dict) and lanes.get(lane_key) is False:
            return True
    return False


def are_watchdog_alerts_enabled(repo: Path) -> bool:
    ctrl = load_control(repo)
    if ctrl.get("status") != "RUNNING":
        return False
    return ctrl.get("watchdogAlerts", True) is not False


def update_control(
    repo: Path,
    *,
    action: str,
    actor: str = "cli",
    reason: str = "",
    sleep_minutes: int | None = None,
) -> dict[str, Any]:
    act = (action or "").strip().upper()
    ctrl = load_control(repo)
    lanes = ctrl.setdefault("lanes", {lane: True for lane in ALL_LANES})
    for lane in ALL_LANES:
        lanes.setdefault(lane, True)

    if act == "START_ALL":
        ctrl["status"] = "RUNNING"
        for lane in ALL_LANES:
            lanes[lane] = True
        ctrl["watchdogAlerts"] = True
    elif act == "SLEEP":
        ctrl["status"] = "SLEEP"
        for lane in ALL_LANES:
            lanes[lane] = True
        ctrl["watchdogAlerts"] = False
        chosen = DEFAULT_SLEEP_MINUTES if sleep_minutes is None else int(sleep_minutes)
        ctrl["sleepMinutes"] = max(10, min(60, chosen))
    elif act == "STOP_ALL":
        ctrl["status"] = "PAUSED"
        for lane in ALL_LANES:
            lanes[lane] = False
        ctrl["watchdogAlerts"] = False
    elif act == "PAUSE_ALERTS_ONLY":
        ctrl["watchdogAlerts"] = False
    elif act.startswith("PAUSE_LANE:"):
        target = act.split(":", 1)[1].strip().upper()
        if target not in ALL_LANES:
            raise ValueError(f"Unknown lane '{target}'. Valid: {', '.join(ALL_LANES)}")
        lanes[target] = False
    elif act.startswith("RESUME_LANE:"):
        target = act.split(":", 1)[1].strip().upper()
        if target not in ALL_LANES:
            raise ValueError(f"Unknown lane '{target}'. Valid: {', '.join(ALL_LANES)}")
        lanes[target] = True
        ctrl["status"] = "RUNNING"
    else:
        raise ValueError(
            f"Unknown action '{action}'. Valid: START_ALL, SLEEP, STOP_ALL, PAUSE_ALERTS_ONLY, "
            "PAUSE_LANE:<LANE>, RESUME_LANE:<LANE>"
        )

    ctrl["updatedBy"] = (actor or "cli").strip()
    ctrl["updatedAt"] = datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")
    ctrl["reason"] = (reason or "").strip()

    out_path = repo / CONTROL_REL_PATH
    out_path.parent.mkdir(parents=True, exist_ok=True)
    out_path.write_text(json.dumps(ctrl, indent=2) + "\n", encoding="utf-8")
    return ctrl


def format_status_line(ctrl: dict[str, Any]) -> str:
    lanes = ctrl.get("lanes", {})
    lane_str = " ".join(f"{k}={'ON' if lanes.get(k, True) else 'OFF'}" for k in ALL_LANES)
    alerts = "ON" if ctrl.get("watchdogAlerts", True) else "OFF"
    status = ctrl.get("status", "RUNNING")
    if status == "SLEEP":
        sleep_min = ctrl.get("sleepMinutes", DEFAULT_SLEEP_MINUTES)
        status_label = f"SLEEP ({sleep_min}m)"
    else:
        status_label = str(status)
    return f"PIPELINE: {status_label} | ALERTS: {alerts} | {lane_str}"


def main() -> int:
    parser = argparse.ArgumentParser(description="Control ops/pipeline_control.json (START/SLEEP/STOP).")
    parser.add_argument("--repo", default=".", help="Repository root.")
    parser.add_argument("--action", default="", help="START_ALL | SLEEP | STOP_ALL | PAUSE_ALERTS_ONLY | PAUSE_LANE:<L> | RESUME_LANE:<L>")
    parser.add_argument("--sleep-minutes", type=int, default=None, help="SLEEP interval in minutes (10..60, default 20).")
    parser.add_argument("--actor", default="cli")
    parser.add_argument("--reason", default="")
    parser.add_argument("--status", action="store_true", help="Print 1-line status and exit.")
    args = parser.parse_args()

    repo = Path(args.repo).resolve()
    if args.action:
        try:
            ctrl = update_control(
                repo,
                action=args.action,
                actor=args.actor,
                reason=args.reason,
                sleep_minutes=args.sleep_minutes,
            )
        except ValueError as exc:
            print(f"ERROR: {exc}", file=sys.stderr)
            return 1
        print(format_status_line(ctrl))
        return 0

    print(format_status_line(load_control(repo)))
    return 0


if __name__ == "__main__":
    sys.exit(main())

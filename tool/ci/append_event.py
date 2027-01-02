#!/usr/bin/env python3
"""Append-only NDJSON event log helper for GrowCrafter Academy agents (ops/events.ndjson)."""

from __future__ import annotations

import argparse
import json
import sys
from datetime import datetime, timezone
from pathlib import Path
from typing import Any

VALID_LANES = ("ENGINE", "WORLD", "CONTENT", "D3D", "OPS", "CI")
DEFAULT_FILE = Path("ops/events.ndjson")


def build_event(
    *,
    agent: str,
    lane: str,
    event: str,
    task: str = "",
    sha: str = "",
    run_id: str = "",
    note: str = "",
    ts: str | None = None,
) -> dict[str, Any]:
    lane_norm = (lane or "").strip().upper()
    if lane_norm not in VALID_LANES:
        raise ValueError(f"Invalid lane '{lane}'. Valid: {', '.join(VALID_LANES)}")
    agent_norm = (agent or "").strip()
    event_norm = (event or "").strip()
    if not agent_norm:
        raise ValueError("Field 'agent' must not be empty.")
    if not event_norm:
        raise ValueError("Field 'event' must not be empty.")
    return {
        "ts": ts or datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "agent": agent_norm,
        "lane": lane_norm,
        "task": (task or "").strip(),
        "event": event_norm,
        "sha": (sha or "").strip(),
        "run_id": (run_id or "").strip(),
        "note": " ".join((note or "").split()),
    }


def append_event(path: Path, entry: dict[str, Any]) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    line = json.dumps(entry, ensure_ascii=False, separators=(",", ":"))
    with path.open("a", encoding="utf-8") as f:
        f.write(line + "\n")


def read_tail(path: Path, n: int) -> list[str]:
    if not path.is_file() or n <= 0:
        return []
    lines = [ln for ln in path.read_text(encoding="utf-8").splitlines() if ln.strip()]
    return lines[-n:]


def main() -> int:
    parser = argparse.ArgumentParser(description="Append or inspect compact NDJSON agent events.")
    parser.add_argument("--file", default=str(DEFAULT_FILE), help="Path to events.ndjson file.")
    parser.add_argument("--tail", type=int, default=0, help="Print the last N event lines and exit.")
    parser.add_argument("--agent", default="", help="Agent name (e.g. gca_cgpt_world, gca_fb_ops, gca_fb_cifix, gca_fb_3d, gca_agy_ctrl).")
    parser.add_argument("--lane", default="", help="Lane: ENGINE|WORLD|CONTENT|D3D|OPS|CI.")
    parser.add_argument("--task", default="", help="Task ID (e.g. CHAR-15F).")
    parser.add_argument("--event", default="", help="Short event name (e.g. REVIEW, READY_FOR_QM, CI_FIX).")
    parser.add_argument("--sha", default="", help="Optional commit SHA.")
    parser.add_argument("--run-id", default="", help="Optional GitHub Actions run ID.")
    parser.add_argument("--note", default="", help="Optional single-line note.")
    args = parser.parse_args()

    path = Path(args.file)
    if args.tail > 0:
        for line in read_tail(path, args.tail):
            print(line)
        return 0

    try:
        entry = build_event(
            agent=args.agent,
            lane=args.lane,
            event=args.event,
            task=args.task,
            sha=args.sha,
            run_id=args.run_id,
            note=args.note,
        )
    except ValueError as exc:
        print(f"ERROR: {exc}", file=sys.stderr)
        return 1

    append_event(path, entry)
    print(json.dumps(entry, ensure_ascii=False, separators=(",", ":")))
    return 0


if __name__ == "__main__":
    sys.exit(main())

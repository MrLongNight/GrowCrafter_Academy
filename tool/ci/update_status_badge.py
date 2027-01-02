#!/usr/bin/env python3
"""Generate a tiny 1x1 status JSON badge for Android widgets (KWGT / HTTP Shortcuts)."""
from __future__ import annotations

import json
import sys
from datetime import datetime, timezone
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
CONTROL_PATH = ROOT / "ops" / "pipeline_control.json"
INBOX_PATH = ROOT / "ops" / "ceo_inbox.json"
OUT_PATH = ROOT / "ops" / "status_badge.json"


def build_badge() -> dict[str, object]:
    ctrl = json.loads(CONTROL_PATH.read_text(encoding="utf-8")) if CONTROL_PATH.exists() else {}
    inbox = json.loads(INBOX_PATH.read_text(encoding="utf-8")) if INBOX_PATH.exists() else {}

    status = str(ctrl.get("status", "UNKNOWN")).upper()
    open_decisions = sum(1 for d in inbox.get("decisions", []) if str(d.get("status", "")).upper() == "OPEN")
    pending_tests = sum(1 for t in inbox.get("apkTests", []) if str(t.get("status", "")).upper() == "PENDING")

    if status == "RUNNING":
        label, color, emoji = "RUN", "#22c55e", "🟢"
    elif status == "SLEEP":
        label, color, emoji = "SLP", "#eab308", "🟡"
    elif status == "PAUSED":
        label, color, emoji = "OFF", "#94a3b8", "⚪"
    else:
        label, color, emoji = "???", "#ef4444", "🔴"

    return {
        "schemaVersion": 1,
        "status": status,
        "label": label,
        "emoji": emoji,
        "color": color,
        "openDecisions": open_decisions,
        "pendingApkTests": pending_tests,
        "text": f"{emoji} {label}" + (f" · {open_decisions}" if open_decisions else ""),
        "updatedAt": datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "pwaUrl": "https://mrlongnight.github.io/GrowCrafter_Academy/",
    }


def main() -> int:
    badge = build_badge()
    OUT_PATH.write_text(json.dumps(badge, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(json.dumps(badge, ensure_ascii=False))
    return 0


if __name__ == "__main__":
    sys.exit(main())

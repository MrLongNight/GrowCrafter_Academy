#!/usr/bin/env python3
"""Update ops/ceo_inbox.json with CEO decisions and APK test verdicts."""

from __future__ import annotations

import argparse
import json
import sys
from datetime import datetime, timezone
from pathlib import Path
from typing import Any

INBOX_REL_PATH = Path("ops/ceo_inbox.json")
VALID_DECISION_VERDICTS = ("APPROVED", "REJECTED", "OPEN")
VALID_APK_VERDICTS = ("PASS", "FAIL", "PENDING")


def load_inbox(repo: Path) -> dict[str, Any]:
    path = repo / INBOX_REL_PATH
    if not path.is_file():
        return {"schemaVersion": 1, "updatedAt": "", "decisions": [], "apkTests": []}
    data = json.loads(path.read_text(encoding="utf-8"))
    if not isinstance(data, dict):
        raise ValueError("ops/ceo_inbox.json must contain a JSON object.")
    data.setdefault("decisions", [])
    data.setdefault("apkTests", [])
    return data


def record_verdict(
    repo: Path,
    *,
    item_id: str,
    verdict: str,
    note: str = "",
    apk_sha: str = "",
    actor: str = "ceo",
) -> dict[str, Any]:
    target_id = (item_id or "").strip()
    verdict_norm = (verdict or "").strip().upper()
    if not target_id:
        raise ValueError("item_id must not be empty.")

    inbox = load_inbox(repo)
    now_iso = datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")
    clean_note = " ".join((note or "").split())
    clean_actor = (actor or "ceo").strip()
    clean_sha = (apk_sha or "").strip()

    for item in inbox.get("decisions", []):
        if isinstance(item, dict) and item.get("id") == target_id:
            if verdict_norm not in VALID_DECISION_VERDICTS:
                raise ValueError(
                    f"Invalid decision verdict '{verdict}' for {target_id}. "
                    f"Valid: {', '.join(VALID_DECISION_VERDICTS)}"
                )
            item["status"] = verdict_norm
            item["note"] = clean_note
            item["updatedBy"] = clean_actor
            item["updatedAt"] = now_iso
            inbox["updatedAt"] = now_iso
            _save_inbox(repo, inbox)
            return {
                "kind": "decision",
                "item_id": target_id,
                "status": verdict_norm,
                "lane": item.get("lane", "OPS"),
                "taskId": item.get("taskId", target_id),
                "title": item.get("title", ""),
            }

    for item in inbox.get("apkTests", []):
        if isinstance(item, dict) and item.get("id") == target_id:
            if verdict_norm not in VALID_APK_VERDICTS:
                raise ValueError(
                    f"Invalid APK test verdict '{verdict}' for {target_id}. "
                    f"Valid: {', '.join(VALID_APK_VERDICTS)}"
                )
            item["status"] = verdict_norm
            item["note"] = clean_note
            if clean_sha:
                item["testedApkSha"] = clean_sha
            item["updatedBy"] = clean_actor
            item["updatedAt"] = now_iso
            inbox["updatedAt"] = now_iso
            _save_inbox(repo, inbox)
            return {
                "kind": "apk_test",
                "item_id": target_id,
                "status": verdict_norm,
                "lane": "OPS",
                "taskId": target_id,
                "title": item.get("title", ""),
            }

    raise ValueError(f"Unknown CEO inbox item_id '{target_id}'.")


def _save_inbox(repo: Path, inbox: dict[str, Any]) -> None:
    out_path = repo / INBOX_REL_PATH
    out_path.parent.mkdir(parents=True, exist_ok=True)
    out_path.write_text(json.dumps(inbox, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")


def main() -> int:
    parser = argparse.ArgumentParser(description="Record a CEO decision or APK test verdict in ops/ceo_inbox.json.")
    parser.add_argument("--repo", default=".", help="Repository root.")
    parser.add_argument("--item-id", required=True, help="Decision or APK test ID (e.g. DEC-D3D-FACE-01, APK-04).")
    parser.add_argument("--verdict", required=True, help="APPROVED|REJECTED|OPEN or PASS|FAIL|PENDING.")
    parser.add_argument("--note", default="", help="Optional single-line note.")
    parser.add_argument("--apk-sha", default="", help="Optional tested APK commit SHA.")
    parser.add_argument("--actor", default="ceo", help="Actor name.")
    args = parser.parse_args()

    try:
        summary = record_verdict(
            Path(args.repo).resolve(),
            item_id=args.item_id,
            verdict=args.verdict,
            note=args.note,
            apk_sha=args.apk_sha,
            actor=args.actor,
        )
    except ValueError as exc:
        print(f"ERROR: {exc}", file=sys.stderr)
        return 1

    print(f"CEO_INBOX: {summary['item_id']} -> {summary['status']} ({summary['kind']})")
    return 0


if __name__ == "__main__":
    sys.exit(main())

#!/usr/bin/env python3
"""Compact, deterministic status & idle-stop helper for GrowCrafter Academy CI/Ops.

Prints a 6-7 line summary covering HEAD, latest DEV Build Pipeline status,
latest-dev-apk sync, specialist idle minutes, recommended action, lane counts,
BACKLOG reserves, stalled lanes, and failed CI job/step names.
"""

from __future__ import annotations

import argparse
import json
import re
import subprocess
import sys
from datetime import datetime, timezone
from pathlib import Path
from typing import Any

_SCRIPT_DIR = Path(__file__).resolve().parent
if str(_SCRIPT_DIR) not in sys.path:
    sys.path.insert(0, str(_SCRIPT_DIR))

from check_workstock import LANES, inspect_workstock  # noqa: E402

DEFAULT_REPO = Path(__file__).resolve().parents[2]
DEFAULT_SLUG = "MrLongNight/GrowCrafter_Academy"
NON_SPECIALIST_GREP = (
    r"^(\[CI-FIX\]|\[QM\]|ops\(pipeline\):|docs\(manager\):|docs\(ops\):|docs\(workflow\):|"
    r"docs\(3d-ops\):|docs\(audit\):|docs\(plan\):|feat\(ops\):|"
    r"feat\(char-pipeline\):|chore\(clean\):|chore\(cleanup\):)"
)
LANE_TAG_GREP: dict[str, str] = {
    "ENGINE": r"^\[(ENG-|DEV-|GAME-|ENGINE)",
    "WORLD": r"^\[(WLD-|WORLD-|CHAR-|PLANT-|ASSETS-)",
    "CONTENT": r"^\[(CNT-|CONTENT-|AUDIO-)",
    "D3D": r"^\[D3D-",
}
LANE_TASK_FILES: dict[str, str] = {
    "ENGINE": "ENGINE.md",
    "WORLD": "WORLD.md",
    "CONTENT": "CONTENT.md",
    "D3D": "3D_DESIGNER.md",
}
_APK_SHA_RE = re.compile(r"\(([0-9a-fA-F]{7,40})\)")
_GITHUB_SLUG_RE = re.compile(r"github\.com[:/](?P<slug>[^/\s]+/[^/\s]+?)(?:\.git)?/?$")
_BACKLOG_SECTION_RE = re.compile(r"^## Reserve `(?P<lane>ENGINE|WORLD|CONTENT|D3D|3D_DESIGNER)`\s*$")


def _run(cmd: list[str], cwd: Path, timeout: int = 20) -> tuple[int, str]:
    try:
        proc = subprocess.run(
            cmd,
            cwd=cwd,
            capture_output=True,
            text=True,
            timeout=timeout,
            check=False,
        )
        return proc.returncode, (proc.stdout or "").strip()
    except (subprocess.TimeoutExpired, FileNotFoundError):
        return 127, ""


def parse_apk_sha(release_title: str) -> str | None:
    """Extract a 7-40 char hex commit SHA from a release title like 'Latest DEV APK (b091e03)'."""
    match = _APK_SHA_RE.search(release_title or "")
    if match is None:
        return None
    return match.group(1).lower()


def determine_action(
    ci_status: str,
    idle_minutes: float | None,
    idle_stop_minutes: int,
) -> str:
    """Decide the next watcher action from CI state and specialist idle time."""
    if ci_status == "RED":
        return "FIX_CI"
    if ci_status == "RUNNING":
        return "WAIT_CI"
    if (
        idle_stop_minutes > 0
        and idle_minutes is not None
        and idle_minutes >= idle_stop_minutes
    ):
        return "STOP_IDLE"
    return "WAIT_NEXT"


def _parse_repo_slug(repo: Path) -> str:
    rc, remote = _run(["git", "remote", "get-url", "origin"], repo)
    if rc == 0 and remote:
        match = _GITHUB_SLUG_RE.search(remote)
        if match:
            return match.group("slug")
    return DEFAULT_SLUG


def _parse_git_commit_age(
    repo: Path,
    now_utc: datetime,
    path_filter: str | None = None,
) -> tuple[str | None, float | None]:
    cmd = [
        "git",
        "log",
        "-n",
        "1",
        "--invert-grep",
        "-E",
        f"--grep={NON_SPECIALIST_GREP}",
        "--format=%h|%cI",
    ]
    if path_filter:
        cmd.extend(["--", path_filter])
    rc, out = _run(cmd, repo)
    if rc != 0 or "|" not in out:
        return None, None
    sha, iso_ts = out.splitlines()[0].split("|", 1)
    try:
        dt = datetime.fromisoformat(iso_ts.replace("Z", "+00:00"))
    except ValueError:
        return sha, None
    minutes = max(0.0, (now_utc - dt.astimezone(timezone.utc)).total_seconds() / 60.0)
    return sha, minutes


def lane_last_specialist_commit_age(
    repo: Path,
    lane: str,
    now_utc: datetime,
) -> tuple[str | None, float | None]:
    """Return the freshest specialist commit age for a lane across task file and commit tag prefix."""
    file_sha, file_age = _parse_git_commit_age(
        repo,
        now_utc,
        path_filter=f"docs/implementation/tasks/{LANE_TASK_FILES.get(lane, f'{lane}.md')}",
    )
    tag_pat = LANE_TAG_GREP.get(lane)
    tag_sha: str | None = None
    tag_age: float | None = None
    if tag_pat:
        cmd = [
            "git",
            "log",
            "-n",
            "1",
            "-E",
            f"--grep={tag_pat}",
            "--format=%h|%cI",
        ]
        rc, out = _run(cmd, repo)
        if rc == 0 and "|" in out:
            sha, iso_ts = out.splitlines()[0].split("|", 1)
            try:
                dt = datetime.fromisoformat(iso_ts.replace("Z", "+00:00"))
                tag_sha = sha
                tag_age = max(0.0, (now_utc - dt.astimezone(timezone.utc)).total_seconds() / 60.0)
            except ValueError:
                pass
    candidates = [(age, sha) for sha, age in ((file_sha, file_age), (tag_sha, tag_age)) if age is not None]
    if not candidates:
        return None, None
    best_age, best_sha = min(candidates, key=lambda item: item[0])
    return best_sha, best_age


def collect_backlog_counts(repo: Path) -> dict[str, int]:
    """Count reserve task headings per lane inside docs/implementation/BACKLOG.md."""
    counts = {lane: 0 for lane in LANES}
    backlog_path = repo / "docs" / "implementation" / "BACKLOG.md"
    if not backlog_path.is_file():
        return counts
    try:
        lines = backlog_path.read_text(encoding="utf-8").splitlines()
    except (OSError, UnicodeError):
        return counts

    active_lane: str | None = None
    for line in lines:
        section_match = _BACKLOG_SECTION_RE.match(line.strip())
        if section_match:
            raw_lane = section_match.group("lane")
            active_lane = "D3D" if raw_lane in ("D3D", "3D_DESIGNER") else raw_lane
            if active_lane == "D3D":
                counts.setdefault("D3D", 0)
            continue
        if line.startswith("## ") and line.startswith("## `") and active_lane in counts:
            counts[active_lane] += 1
        elif line.startswith("## "):
            active_lane = None
    return counts


def collect_git_info(
    repo: Path,
    now_utc: datetime,
    workstock: dict[str, Any],
    stall_hours: float,
) -> dict[str, Any]:
    """Collect HEAD, specialist idle time, and stalled lanes from git history."""
    rc, head_sha = _run(["git", "rev-parse", "--short", "HEAD"], repo)
    head = head_sha if rc == 0 and head_sha else "unknown"
    last_sha, idle_minutes = _parse_git_commit_age(repo, now_utc)

    stalled: list[str] = []
    lane_counts = workstock.get("lanes", {})
    for lane in LANES:
        counts = lane_counts.get(lane, {})
        has_work = (
            counts.get("OPEN", 0)
            + counts.get("IN_PROGRESS", 0)
            + counts.get("REWORK", 0)
        ) > 0
        if not has_work:
            continue
        _, lane_minutes = _parse_git_commit_age(
            repo, now_utc, path_filter=f"docs/implementation/tasks/{lane}.md"
        )
        if lane_minutes is not None and lane_minutes >= stall_hours * 60.0:
            stalled.append(f"{lane}({lane_minutes / 60.0:.1f}h)")

    return {
        "head": head,
        "lastSpecialistSha": last_sha,
        "idleMinutes": round(idle_minutes, 1) if idle_minutes is not None else None,
        "stalled": stalled,
    }


def collect_gh_info(repo: Path, head_sha: str) -> dict[str, Any]:
    """Query GitHub Actions and latest-dev-apk release via gh CLI."""
    result: dict[str, Any] = {
        "ciStatus": "UNKNOWN",
        "runId": None,
        "runSha": None,
        "failed": [],
        "apkStatus": "MISSING",
        "apkSha": None,
    }

    rc, runs_out = _run(
        [
            "gh",
            "run",
            "list",
            "--workflow",
            "dev-build-pipeline.yml",
            "--branch",
            "main",
            "--limit",
            "1",
            "--json",
            "databaseId,status,conclusion,headSha,displayTitle",
        ],
        repo,
    )
    runs: list[dict[str, Any]] = []
    if rc == 0 and runs_out:
        try:
            parsed = json.loads(runs_out)
            if isinstance(parsed, list):
                runs = parsed
        except json.JSONDecodeError:
            runs = []

    if not runs:
        rc, fallback_out = _run(
            [
                "gh",
                "run",
                "list",
                "--limit",
                "10",
                "--json",
                "databaseId,status,conclusion,headSha,displayTitle",
            ],
            repo,
        )
        if rc == 0 and fallback_out:
            try:
                parsed = json.loads(fallback_out)
                if isinstance(parsed, list):
                    runs = [
                        r
                        for r in parsed
                        if "DEV · Build Pipeline" in str(r.get("displayTitle", ""))
                    ][:1]
            except json.JSONDecodeError:
                runs = []

    if runs:
        run = runs[0]
        run_id = run.get("databaseId")
        run_sha = str(run.get("headSha", ""))[:7] or None
        status = str(run.get("status", "")).lower()
        conclusion = str(run.get("conclusion", "")).lower()
        result["runId"] = run_id
        result["runSha"] = run_sha
        if status in {"queued", "in_progress", "waiting", "pending", "requested"}:
            result["ciStatus"] = "RUNNING"
        elif conclusion == "success":
            result["ciStatus"] = "GREEN"
        elif conclusion in {"failure", "timed_out", "action_required"}:
            result["ciStatus"] = "RED"
            if run_id is not None:
                slug = _parse_repo_slug(repo)
                j_rc, jobs_out = _run(
                    [
                        "gh",
                        "api",
                        f"repos/{slug}/actions/runs/{run_id}/jobs",
                        "--jq",
                        '.jobs[] | select(.conclusion=="failure") | {name, steps: [.steps[] | select(.conclusion=="failure") | .name]}',
                    ],
                    repo,
                )
                if j_rc == 0 and jobs_out:
                    failed_items: list[str] = []
                    for line in jobs_out.splitlines():
                        line = line.strip()
                        if not line:
                            continue
                        try:
                            job = json.loads(line)
                            name = str(job.get("name", "job"))
                            steps = [str(s) for s in job.get("steps", [])]
                            step_text = ", ".join(steps) if steps else "failed"
                            failed_items.append(f"{name}: {step_text}")
                        except json.JSONDecodeError:
                            failed_items.append(line)
                    result["failed"] = failed_items

    rc, rel_out = _run(["gh", "release", "view", "latest-dev-apk", "--json", "name"], repo)
    if rc == 0 and rel_out:
        try:
            rel = json.loads(rel_out)
            apk_sha = parse_apk_sha(str(rel.get("name", "")))
            result["apkSha"] = apk_sha
            if apk_sha and head_sha != "unknown":
                if head_sha.lower().startswith(apk_sha[:7]) or apk_sha.startswith(
                    head_sha.lower()[:7]
                ):
                    result["apkStatus"] = "SYNC"
                else:
                    result["apkStatus"] = "STALE"
            elif apk_sha:
                result["apkStatus"] = "STALE"
        except json.JSONDecodeError:
            pass

    return result


def collect_status(
    repo: Path,
    *,
    idle_stop_minutes: int = 0,
    stall_hours: float = 2.0,
    skip_gh: bool = False,
    now_utc: datetime | None = None,
) -> dict[str, Any]:
    """Assemble the complete read-only status dictionary."""
    now = now_utc or datetime.now(timezone.utc)
    workstock = inspect_workstock(repo)
    git_info = collect_git_info(repo, now, workstock, stall_hours)
    backlog = collect_backlog_counts(repo)
    gh_info = (
        {
            "ciStatus": "UNKNOWN",
            "runId": None,
            "runSha": None,
            "failed": [],
            "apkStatus": "MISSING",
            "apkSha": None,
        }
        if skip_gh
        else collect_gh_info(repo, git_info["head"])
    )
    action = determine_action(
        gh_info["ciStatus"],
        git_info["idleMinutes"],
        idle_stop_minutes,
    )
    status: dict[str, Any] = {
        "head": git_info["head"],
        "lastSpecialistSha": git_info["lastSpecialistSha"],
        "idleMinutes": git_info["idleMinutes"],
        "ciStatus": gh_info["ciStatus"],
        "runId": gh_info["runId"],
        "runSha": gh_info["runSha"],
        "failed": gh_info["failed"],
        "apkStatus": gh_info["apkStatus"],
        "apkSha": gh_info["apkSha"],
        "action": action,
        "lanes": workstock["lanes"],
        "workstockErrors": workstock["errors"],
        "backlog": backlog,
        "stalled": git_info["stalled"],
    }
    optional_d3d = workstock.get("optionalLanes", {}).get("D3D")
    if optional_d3d:
        status["d3d"] = {**optional_d3d, "BACKLOG": backlog.get("D3D", 0)}
    return status


def format_report(data: dict[str, Any]) -> str:
    """Format status data into a compact 6-7 line text summary."""
    head = data["head"]
    ci_status = data["ciStatus"]
    run_id = data.get("runId")
    run_sha = data.get("runSha") or "-"
    run_label = f"#{run_id} @ {run_sha}" if run_id is not None else "n/a"

    apk_status = data["apkStatus"]
    apk_sha = data.get("apkSha")
    if apk_status == "SYNC" and apk_sha:
        apk_label = f"SYNC ({apk_sha[:7]})"
    elif apk_status == "STALE" and apk_sha:
        apk_label = f"STALE ({apk_sha[:7]} != {head})"
    else:
        apk_label = apk_status

    idle_val = data.get("idleMinutes")
    idle_text = f"{idle_val:.1f}" if isinstance(idle_val, (int, float)) else "n/a"
    last_sha = data.get("lastSpecialistSha") or "n/a"

    lanes = data["lanes"]
    def _triple(status: str) -> str:
        return "/".join(str(lanes[lane][status]) for lane in LANES)

    backlog = data["backlog"]
    backlog_text = "/".join(str(backlog.get(lane, 0)) for lane in LANES)

    stalled = data.get("stalled") or []
    stalled_text = ", ".join(stalled) if stalled else "none"

    failed = data.get("failed") or []
    failed_text = " | ".join(failed) if failed else "none"

    lines = [
        f"HEAD: {head} | CI: {ci_status} ({run_label}) | APK: {apk_label}",
        f"IDLE_MIN: {idle_text} (last specialist: {last_sha}) | ACTION: {data['action']}",
        f"OPEN E/W/C: {_triple('OPEN')} | READY E/W/C: {_triple('READY_FOR_QM')} | REWORK E/W/C: {_triple('REWORK')}",
        f"BACKLOG E/W/C: {backlog_text}",
        f"STALLED: {stalled_text}",
        f"FAILED: {failed_text}",
    ]
    d3d = data.get("d3d")
    if isinstance(d3d, dict):
        lines.append(
            f"D3D: OPEN={d3d.get('OPEN', 0)} | REWORK={d3d.get('REWORK', 0)} | "
            f"READY={d3d.get('READY_FOR_QM', 0)} | REVIEW={d3d.get('REVIEW', 0)} | "
            f"BACKLOG={d3d.get('BACKLOG', 0)}"
        )
    ws_errors = data.get("workstockErrors") or []
    if ws_errors:
        lines.append(f"WORKSTOCK_ERRORS: {len(ws_errors)}")
    return "\n".join(lines)


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--repo", type=Path, default=DEFAULT_REPO)
    parser.add_argument("--idle-stop", type=int, default=0)
    parser.add_argument("--stall-hours", type=float, default=2.0)
    parser.add_argument("--skip-gh", action="store_true")
    parser.add_argument("--json", action="store_true")
    args = parser.parse_args(argv)

    data = collect_status(
        args.repo.resolve(),
        idle_stop_minutes=args.idle_stop,
        stall_hours=args.stall_hours,
        skip_gh=args.skip_gh,
    )
    if args.json:
        print(json.dumps(data, indent=2, sort_keys=True))
    else:
        print(format_report(data))
    return 0


if __name__ == "__main__":
    sys.exit(main())

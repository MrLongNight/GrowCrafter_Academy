#!/usr/bin/env python3
"""Interruptible heartbeat wait helper for Freebuff synchronous terminal loops.

Always checks FIRST, waits SECOND. Never runs an infinite loop. Prints a
flushed 1-line heartbeat every --poll seconds so the user sees live progress.

Exit codes:
  0  - Wake event (CI_FAILED, NEW_COMMIT, READY_FOR_QM, LOW_WORKSTOCK)
  10 - Timeout (--max-seconds reached with no change)
  20 - Idle stop (specialist IDLE_MIN >= --idle-stop)
"""

from __future__ import annotations

import argparse
import re
import subprocess
import sys
import time
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
CI_STATUS_SCRIPT = ROOT / "tool" / "ci" / "ci_status.py"
_SCRIPT_DIR = Path(__file__).resolve().parent
if str(_SCRIPT_DIR) not in sys.path:
    sys.path.insert(0, str(_SCRIPT_DIR))
from pipeline_control import get_pipeline_status, is_pipeline_paused  # noqa: E402

EXIT_WAKE = 0
EXIT_TIMEOUT = 10
EXIT_IDLE_STOP = 20


def run_ci_status(repo: str | None = None) -> str:
    """Runs tool/ci/ci_status.py and returns its stdout."""
    cmd = [sys.executable, str(CI_STATUS_SCRIPT)]
    if repo:
        cmd.extend(["--repo", repo])
    try:
        proc = subprocess.run(
            cmd,
            cwd=str(ROOT),
            capture_output=True,
            text=True,
            timeout=30,
            check=False,
        )
        return (proc.stdout or "").strip()
    except (subprocess.SubprocessError, OSError) as exc:
        return f"ERROR: ci_status failed: {exc}"


def get_remote_head(remote: str = "origin", branch: str = "main") -> str | None:
    """Returns the 40-char SHA of remote/branch via git ls-remote, or None."""
    try:
        proc = subprocess.run(
            ["git", "ls-remote", remote, f"refs/heads/{branch}"],
            cwd=str(ROOT),
            capture_output=True,
            text=True,
            timeout=20,
            check=False,
        )
        if proc.returncode != 0 or not proc.stdout.strip():
            return None
        return proc.stdout.strip().split()[0]
    except (subprocess.SubprocessError, OSError):
        return None


def parse_status(output: str) -> dict[str, object]:
    """Parses the compact 6-line output of tool/ci/ci_status.py."""
    info: dict[str, object] = {
        "head": "unknown",
        "ci_state": "UNKNOWN",
        "idle_min": 0.0,
        "action": "UNKNOWN",
        "open_counts": (6, 6, 6),
        "ready_counts": (0, 0, 0),
        "rework_counts": (0, 0, 0),
    }
    m = re.search(r"HEAD:\s*([0-9a-fA-F]+)", output)
    if m:
        info["head"] = m.group(1)
    m = re.search(r"CI:\s*([A-Z_]+)", output)
    if m:
        info["ci_state"] = m.group(1)
    m = re.search(r"IDLE_MIN:\s*([0-9]+(?:\.[0-9]+)?)", output)
    if m:
        info["idle_min"] = float(m.group(1))
    m = re.search(r"ACTION:\s*([A-Z_]+)", output)
    if m:
        info["action"] = m.group(1)
    m = re.search(r"OPEN E/W/C:\s*(\d+)/(\d+)/(\d+)", output)
    if m:
        info["open_counts"] = tuple(int(g) for g in m.groups())
    m = re.search(r"READY E/W/C:\s*(\d+)/(\d+)/(\d+)", output)
    if m:
        info["ready_counts"] = tuple(int(g) for g in m.groups())
    m = re.search(r"REWORK E/W/C:\s*(\d+)/(\d+)/(\d+)", output)
    if m:
        info["rework_counts"] = tuple(int(g) for g in m.groups())
    return info


def evaluate_wake(
    status: dict[str, object],
    *,
    baseline_head: str | None,
    current_remote_head: str | None,
    idle_stop: float,
    wake_on_ready: bool = True,
    wake_on_low_stock: bool = True,
) -> tuple[int, str] | None:
    """Returns (exit_code, reason_line) if loop should exit now, else None."""
    idle_min = float(status.get("idle_min", 0.0))  # type: ignore[arg-type]
    ci_state = str(status.get("ci_state", "UNKNOWN"))
    action = str(status.get("action", "UNKNOWN"))
    ready = status.get("ready_counts", (0, 0, 0))
    open_c = status.get("open_counts", (6, 6, 6))

    if ci_state in ("RED", "FAILURE", "FAILED") or action == "FIX_CI":
        return EXIT_WAKE, f"WAKE: CI_FAILED (ci={ci_state}, action={action})"

    if (
        baseline_head
        and current_remote_head
        and current_remote_head != baseline_head
    ):
        return (
            EXIT_WAKE,
            f"WAKE: NEW_COMMIT ({baseline_head[:7]} -> {current_remote_head[:7]})",
        )

    if wake_on_ready and isinstance(ready, tuple) and sum(ready) > 0:
        return EXIT_WAKE, f"WAKE: READY_FOR_QM (E/W/C={ready[0]}/{ready[1]}/{ready[2]})"

    if (
        wake_on_low_stock
        and isinstance(open_c, tuple)
        and any(c < 6 for c in open_c)
    ):
        return (
            EXIT_WAKE,
            f"WAKE: LOW_WORKSTOCK (E/W/C={open_c[0]}/{open_c[1]}/{open_c[2]})",
        )

    if idle_stop > 0 and idle_min >= idle_stop:
        return EXIT_IDLE_STOP, f"STOP: IDLE {idle_min:.1f}m >= {idle_stop:.1f}m"

    return None


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(
        description="Check-first interruptible wait helper with flushed heartbeats."
    )
    parser.add_argument("--max-seconds", type=int, default=600)
    parser.add_argument("--poll", type=int, default=30)
    parser.add_argument("--idle-stop", type=float, default=40.0)
    parser.add_argument("--repo", type=str, default=None)
    parser.add_argument("--check-only", action="store_true")
    parser.add_argument("--no-wake-ready", action="store_true")
    parser.add_argument("--no-wake-stock", action="store_true")
    args = parser.parse_args(argv)

    poll = max(1, args.poll)
    max_seconds = max(0, args.max_seconds)

    if is_pipeline_paused(ROOT):
        status_tag = "PIPELINE_SLEEP" if get_pipeline_status(ROOT) == "SLEEP" else "PIPELINE_PAUSED"
        print(f"STOP: {status_tag} (ops/pipeline_control.json)", flush=True)
        return EXIT_IDLE_STOP

    baseline_remote = get_remote_head()
    raw = run_ci_status(args.repo)
    status = parse_status(raw)
    decision = evaluate_wake(
        status,
        baseline_head=baseline_remote,
        current_remote_head=baseline_remote,
        idle_stop=args.idle_stop,
        wake_on_ready=not args.no_wake_ready,
        wake_on_low_stock=not args.no_wake_stock,
    )
    if decision is not None:
        code, line = decision
        print(line, flush=True)
        return code

    if args.check_only or max_seconds == 0:
        print(
            f"TIMEOUT: NO_CHANGE | head={status['head']} | ci={status['ci_state']} | idle={status['idle_min']}m",
            flush=True,
        )
        return EXIT_TIMEOUT

    start = time.monotonic()
    while True:
        elapsed = int(time.monotonic() - start)
        if elapsed >= max_seconds:
            print(
                f"TIMEOUT: NO_CHANGE ({elapsed}s/{max_seconds}s) | head={status['head']} | ci={status['ci_state']}",
                flush=True,
            )
            return EXIT_TIMEOUT

        sleep_for = min(poll, max_seconds - elapsed)
        time.sleep(sleep_for)
        elapsed = int(time.monotonic() - start)

        current_remote = get_remote_head()
        raw = run_ci_status(args.repo)
        status = parse_status(raw)
        head_short = (current_remote or str(status["head"]))[:7]
        print(
            f"WAIT {elapsed:03d}s/{max_seconds}s | head={head_short} | ci={status['ci_state']} | idle={status['idle_min']}m",
            flush=True,
        )

        decision = evaluate_wake(
            status,
            baseline_head=baseline_remote,
            current_remote_head=current_remote,
            idle_stop=args.idle_stop,
            wake_on_ready=not args.no_wake_ready,
            wake_on_low_stock=not args.no_wake_stock,
        )
        if decision is not None:
            code, line = decision
            print(line, flush=True)
            return code


if __name__ == "__main__":
    raise SystemExit(main())

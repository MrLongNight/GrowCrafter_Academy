#!/usr/bin/env python3
"""Central, deduplicated ntfy.sh alert gate for GrowCrafter Academy.

Designed to run inside .github/workflows/ops-watchdog.yml (0 LLM tokens) so no
individual agent chat needs to spam push notifications.
"""

from __future__ import annotations

import argparse
import base64
import json
import os
import subprocess
import sys
import tempfile
import time
import urllib.error
import urllib.parse
import urllib.request
from datetime import datetime, timezone
from pathlib import Path
from typing import Any

_SCRIPT_DIR = Path(__file__).resolve().parent
if str(_SCRIPT_DIR) not in sys.path:
    sys.path.insert(0, str(_SCRIPT_DIR))

from check_workstock import LANES, inspect_workstock  # noqa: E402
from ci_status import (  # noqa: E402
    DEFAULT_REPO,
    _parse_repo_slug,
    collect_backlog_counts,
    lane_last_specialist_commit_age,
    parse_apk_sha,
)

APK_RELEASE_URL_TEMPLATE = "https://github.com/{slug}/releases/tag/latest-dev-apk"


def _parse_iso(ts: str) -> datetime | None:
    if not ts:
        return None
    try:
        return datetime.fromisoformat(ts.replace("Z", "+00:00")).astimezone(timezone.utc)
    except ValueError:
        return None


def _run_json(cmd: list[str], cwd: Path, timeout: int = 20) -> Any:
    try:
        proc = subprocess.run(cmd, cwd=cwd, capture_output=True, text=True, timeout=timeout, check=False)
        if proc.returncode != 0 or not (proc.stdout or "").strip():
            return None
        return json.loads(proc.stdout)
    except (subprocess.TimeoutExpired, FileNotFoundError, json.JSONDecodeError):
        return None


def load_state(path: Path) -> dict[str, Any]:
    if not path.is_file():
        return {"schemaVersion": 1, "sent": {}}
    try:
        data = json.loads(path.read_text(encoding="utf-8"))
        if isinstance(data, dict) and isinstance(data.get("sent"), dict):
            return data
    except (OSError, json.JSONDecodeError):
        pass
    return {"schemaVersion": 1, "sent": {}}


def save_state(path: Path, state: dict[str, Any]) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(state, indent=2, sort_keys=True) + "\n", encoding="utf-8")


def should_send(
    state: dict[str, Any],
    alert_key: str,
    now_utc: datetime,
    *,
    one_shot: bool,
    cooldown_minutes: int,
) -> bool:
    last_ts_str = state.get("sent", {}).get(alert_key)
    if not last_ts_str:
        return True
    if one_shot:
        return False
    last_dt = _parse_iso(str(last_ts_str))
    if last_dt is None:
        return True
    age_min = (now_utc - last_dt).total_seconds() / 60.0
    return age_min >= cooldown_minutes


def evaluate_alerts(
    *,
    now_utc: datetime,
    slug: str,
    open_counts: dict[str, int],
    ready_counts: dict[str, int] | None = None,
    lane_idle_minutes: dict[str, float | None],
    backlog_counts: dict[str, int],
    latest_dev_run: dict[str, Any] | None,
    latest_char_run: dict[str, Any] | None,
    apk_sha: str | None,
    d3d_counts: dict[str, int] | None = None,
    d3d_backlog: int | None = None,
    stall_minutes: int = 45,
    ci_red_minutes: int = 30,
    backlog_min: int = 6,
    cooldown_minutes: int = 240,
    starved_cooldown_minutes: int = 120,
    backlog_cooldown_minutes: int = 720,
    max_recent_hours: float = 6.0,
) -> list[dict[str, Any]]:
    """Pure decision function returning candidate alerts with dedupe metadata."""
    alerts: list[dict[str, Any]] = []
    ready_map = ready_counts or {}

    # 1a. STARVED lanes (OPEN == 0 while READY_FOR_QM > 0 or BACKLOG > 0)
    for lane in LANES:
        open_cnt = open_counts.get(lane, 0)
        ready_cnt = ready_map.get(lane, 0)
        backlog_cnt = backlog_counts.get(lane, 0)
        if open_cnt == 0 and (ready_cnt > 0 or backlog_cnt > 0):
            idle = lane_idle_minutes.get(lane)
            idle_txt = f"seit {int(idle)} Min. kein Commit" if idle is not None else "kein aktiver Vorrat"
            alerts.append(
                {
                    "key": f"lane-starved:{lane}",
                    "one_shot": False,
                    "cooldown_minutes": starved_cooldown_minutes,
                    "title": f"GCA: Lane {lane} leer (0 OPEN, {ready_cnt} READY_FOR_QM)",
                    "priority": "high",
                    "tags": "inbox_tray,warning",
                    "message": (
                        f"Lane {lane} hat 0 OPEN-Tasks ({ready_cnt} READY_FOR_QM, {backlog_cnt} im Backlog; {idle_txt}). "
                        f"Bitte /gca_fb_ops starten (oder /gca_agy_ctrl fill)!"
                    ),
                    "click": f"https://github.com/{slug}/blob/main/docs/implementation/tasks/{lane}.md",
                }
            )

    # 1b. STALLED lanes (OPEN > 0 and no specialist commit for >= stall_minutes)
    for lane in LANES:
        if open_counts.get(lane, 0) <= 0:
            continue
        idle = lane_idle_minutes.get(lane)
        if idle is not None and idle >= stall_minutes:
            alerts.append(
                {
                    "key": f"stalled:{lane}",
                    "one_shot": False,
                    "cooldown_minutes": cooldown_minutes,
                    "title": f"GCA: Lane {lane} steht ({int(idle)} Min.)",
                    "priority": "urgent",
                    "tags": "rotating_light,warning",
                    "message": f"Lane {lane} hat {open_counts[lane]} OPEN-Tasks, aber seit {int(idle)} Min. keinen Spezialisten-Commit.",
                    "click": f"https://github.com/{slug}/blob/main/docs/implementation/tasks/{lane}.md",
                }
            )

    # 2. DEV · Build Pipeline red for >= ci_red_minutes
    if latest_dev_run and latest_dev_run.get("status") == "completed" and latest_dev_run.get("conclusion") == "failure":
        run_dt = _parse_iso(str(latest_dev_run.get("updatedAt") or latest_dev_run.get("createdAt") or ""))
        age_min = (now_utc - run_dt).total_seconds() / 60.0 if run_dt else None
        if age_min is not None and age_min >= ci_red_minutes:
            sha_short = str(latest_dev_run.get("headSha") or "unknown")[:7]
            run_id = latest_dev_run.get("databaseId")
            alerts.append(
                {
                    "key": f"ci-red:{sha_short}",
                    "one_shot": False,
                    "cooldown_minutes": cooldown_minutes,
                    "title": f"GCA: DEV CI rot seit {int(age_min)} Min. ({sha_short})",
                    "priority": "urgent",
                    "tags": "x,fire",
                    "message": f"Run #{run_id} ist fehlgeschlagen — bitte /gca_fb_cifix pruefen.",
                    "click": str(latest_dev_run.get("url") or f"https://github.com/{slug}/actions"),
                }
            )

    # 3. New successful 3D character run (one-shot per run_id, ignore stale > max_recent_hours)
    if latest_char_run and latest_char_run.get("status") == "completed" and latest_char_run.get("conclusion") == "success":
        run_dt = _parse_iso(str(latest_char_run.get("updatedAt") or latest_char_run.get("createdAt") or ""))
        is_recent = run_dt is None or ((now_utc - run_dt).total_seconds() / 3600.0) <= max_recent_hours
        if is_recent:
            run_id = str(latest_char_run.get("databaseId") or "")
            if run_id:
                alerts.append(
                    {
                        "key": f"char-done:{run_id}",
                        "one_shot": True,
                        "cooldown_minutes": 0,
                        "title": "GCA: Neues 3D-Vergleichsblatt fertig",
                        "priority": "high",
                        "tags": "sparkles,art",
                        "message": f"CHAR · Kaggle GPU Pipeline #{run_id} ist gruen. Bereit zur Abnahme.",
                        "click": str(latest_char_run.get("url") or f"https://github.com/{slug}/actions/runs/{run_id}"),
                    }
                )

    # 4. New green Dev APK (one-shot per SHA)
    if apk_sha:
        alerts.append(
            {
                "key": f"apk-ready:{apk_sha.lower()}",
                "one_shot": True,
                "cooldown_minutes": 0,
                "title": f"GCA: Neue Dev-APK bereit ({apk_sha[:7]})",
                "priority": "high",
                "tags": "package,android",
                "message": f"Neuer latest-dev-apk Release fuer Commit {apk_sha[:7]} verfuegbar.",
                "click": APK_RELEASE_URL_TEMPLATE.format(slug=slug),
            }
        )

    # 5. BACKLOG LOW (< backlog_min in a lane)
    for lane in LANES:
        cnt = backlog_counts.get(lane, 0)
        if cnt < backlog_min:
            alerts.append(
                {
                    "key": f"backlog-low:{lane}",
                    "one_shot": False,
                    "cooldown_minutes": backlog_cooldown_minutes,
                    "title": f"GCA: BACKLOG LOW ({lane}: {cnt})",
                    "priority": "high",
                    "tags": "clipboard",
                    "message": f"Reserve fuer {lane} liegt unter {backlog_min}. Bitte /gca_agy_ctrl plan in Antigravity ausfuehren.",
                    "click": f"https://github.com/{slug}/blob/main/docs/implementation/BACKLOG.md",
                }
            )

    # 6. 3D Designer (D3D) lane alerts
    if d3d_counts:
        d3d_ready = int(d3d_counts.get("READY_FOR_QM", 0))
        if d3d_ready > 0:
            alerts.append(
                {
                    "key": "d3d-ready",
                    "one_shot": False,
                    "cooldown_minutes": 180,
                    "title": f"GCA: 3D-Designer READY_FOR_QM ({d3d_ready})",
                    "priority": "high",
                    "tags": "art,white_check_mark",
                    "message": f"3D_DESIGNER.md hat {d3d_ready} Aufgabe(n) bereit zur QM-Pruefung (/gca_fb_ops).",
                    "click": f"https://github.com/{slug}/blob/main/docs/implementation/tasks/3D_DESIGNER.md",
                }
            )
        d3d_review = int(d3d_counts.get("REVIEW", 0))
        if d3d_review > 0:
            alerts.append(
                {
                    "key": "d3d-review",
                    "one_shot": False,
                    "cooldown_minutes": 360,
                    "title": f"GCA: 3D-Abnahme wartet ({d3d_review})",
                    "priority": "high",
                    "tags": "eyes,art",
                    "message": f"3D_DESIGNER.md hat {d3d_review} 3D-Asset(s) im Status REVIEW — bitte in Control App / Chat abnehmen.",
                    "click": f"https://github.com/{slug}/blob/main/docs/implementation/tasks/3D_DESIGNER.md",
                }
            )
    if d3d_backlog is not None and d3d_backlog < 3:
        alerts.append(
            {
                "key": "backlog-low:D3D",
                "one_shot": False,
                "cooldown_minutes": backlog_cooldown_minutes,
                "title": f"GCA: BACKLOG LOW (D3D: {d3d_backlog})",
                "priority": "high",
                "tags": "clipboard,art",
                "message": "3D-Designer Reserve unter 3 — bitte /gca_agy_ctrl plan ausfuehren.",
                "click": f"https://github.com/{slug}/blob/main/docs/implementation/BACKLOG.md",
            }
        )

    return alerts


def send_ntfy(topic: str, alert: dict[str, Any]) -> None:
    url = f"https://ntfy.sh/{topic}"
    data = str(alert["message"]).encode("utf-8")
    req = urllib.request.Request(url, data=data, method="POST")
    req.add_header("Title", str(alert["title"]))
    req.add_header("Priority", str(alert["priority"]))
    req.add_header("Tags", str(alert["tags"]))
    if alert.get("click"):
        req.add_header("Click", str(alert["click"]))
    with urllib.request.urlopen(req, timeout=15) as resp:
        resp.read()


def _b64url(data: bytes) -> str:
    return base64.urlsafe_b64encode(data).rstrip(b"=").decode("ascii")


def _sign_rs256_jwt(private_key_pem: str, payload: dict[str, Any]) -> str:
    header = {"alg": "RS256", "typ": "JWT"}
    signing_input = f"{_b64url(json.dumps(header, separators=(',', ':')).encode('utf-8'))}.{_b64url(json.dumps(payload, separators=(',', ':')).encode('utf-8'))}".encode("ascii")
    tmp_path = None
    try:
        fd, tmp_path = tempfile.mkstemp(prefix="gca_fcm_", suffix=".pem")
        with os.fdopen(fd, "w", encoding="utf-8") as f:
            f.write(private_key_pem)
        proc = subprocess.run(
            ["openssl", "dgst", "-sha256", "-sign", tmp_path],
            input=signing_input,
            capture_output=True,
            timeout=15,
            check=True,
        )
        return f"{signing_input.decode('ascii')}.{_b64url(proc.stdout)}"
    finally:
        if tmp_path:
            try:
                os.unlink(tmp_path)
            except OSError:
                pass


def fetch_fcm_access_token(sa_info: dict[str, Any], now_ts: int | None = None) -> str:
    iat = int(time.time() if now_ts is None else now_ts)
    token_uri = str(sa_info.get("token_uri") or "https://oauth2.googleapis.com/token")
    assertion = _sign_rs256_jwt(
        str(sa_info["private_key"]),
        {
            "iss": str(sa_info["client_email"]),
            "scope": "https://www.googleapis.com/auth/firebase.messaging",
            "aud": token_uri,
            "iat": iat,
            "exp": iat + 3600,
        },
    )
    body = urllib.parse.urlencode(
        {"grant_type": "urn:ietf:params:oauth:grant-type:jwt-bearer", "assertion": assertion}
    ).encode("utf-8")
    req = urllib.request.Request(token_uri, data=body, method="POST")
    req.add_header("Content-Type", "application/x-www-form-urlencoded")
    with urllib.request.urlopen(req, timeout=15) as resp:
        data = json.loads(resp.read().decode("utf-8"))
    return str(data["access_token"])


def build_fcm_payload(device_token: str, alert: dict[str, Any]) -> dict[str, Any]:
    click_url = str(alert.get("click") or "https://mrlongnight.github.io/GrowCrafter_Academy/")
    return {
        "message": {
            "token": device_token,
            "data": {
                "title": str(alert.get("title") or "GCA Pipeline Control"),
                "body": str(alert.get("message") or ""),
                "url": click_url,
                "key": str(alert.get("key") or "gca-alert"),
                "priority": str(alert.get("priority") or "default"),
            },
            "webpush": {
                "headers": {"Urgency": "high" if alert.get("priority") in ("urgent", "high") else "normal"},
                "fcm_options": {"link": click_url},
            },
        }
    }


def send_fcm(
    sa_info: dict[str, Any],
    device_token: str,
    alert: dict[str, Any],
    access_token: str | None = None,
) -> None:
    project_id = str(sa_info["project_id"])
    token = access_token or fetch_fcm_access_token(sa_info)
    url = f"https://fcm.googleapis.com/v1/projects/{project_id}/messages:send"
    data = json.dumps(build_fcm_payload(device_token, alert)).encode("utf-8")
    req = urllib.request.Request(url, data=data, method="POST")
    req.add_header("Authorization", f"Bearer {token}")
    req.add_header("Content-Type", "application/json; charset=UTF-8")
    with urllib.request.urlopen(req, timeout=15) as resp:
        resp.read()


def gather_live_inputs(repo: Path, now_utc: datetime) -> dict[str, Any]:
    slug = _parse_repo_slug(repo)
    workstock = inspect_workstock(repo)
    open_counts = {lane: int(workstock.get("lanes", {}).get(lane, {}).get("OPEN", 0)) for lane in LANES}
    ready_counts = {lane: int(workstock.get("lanes", {}).get(lane, {}).get("READY_FOR_QM", 0)) for lane in LANES}
    backlog_counts = collect_backlog_counts(repo)

    lane_idle: dict[str, float | None] = {}
    for lane in LANES:
        _, age = lane_last_specialist_commit_age(repo, lane, now_utc)
        lane_idle[lane] = age

    dev_runs = _run_json(
        [
            "gh",
            "run",
            "list",
            "--workflow=DEV · Build Pipeline",
            "--limit",
            "1",
            "--json",
            "databaseId,status,conclusion,headSha,createdAt,updatedAt,url",
        ],
        repo,
    )
    latest_dev = dev_runs[0] if isinstance(dev_runs, list) and dev_runs else None

    char_runs = _run_json(
        [
            "gh",
            "run",
            "list",
            "--workflow=char-kaggle.yml",
            "--limit",
            "1",
            "--json",
            "databaseId,status,conclusion,headSha,createdAt,updatedAt,url",
        ],
        repo,
    )
    latest_char = char_runs[0] if isinstance(char_runs, list) and char_runs else None

    rel = _run_json(["gh", "release", "view", "latest-dev-apk", "--json", "name,publishedAt"], repo)
    apk_sha = parse_apk_sha(str(rel.get("name", ""))) if isinstance(rel, dict) else None

    return {
        "slug": slug,
        "open_counts": open_counts,
        "ready_counts": ready_counts,
        "lane_idle_minutes": lane_idle,
        "backlog_counts": backlog_counts,
        "latest_dev_run": latest_dev,
        "latest_char_run": latest_char,
        "apk_sha": apk_sha,
        "d3d_counts": workstock.get("optionalLanes", {}).get("D3D"),
        "d3d_backlog": backlog_counts.get("D3D"),
    }


def main() -> int:
    parser = argparse.ArgumentParser(description="Evaluate and send deduplicated ntfy watchdog alerts.")
    parser.add_argument("--repo", default=str(DEFAULT_REPO))
    parser.add_argument("--state-file", default=".git/ntfy_gate_state.json")
    parser.add_argument("--stall-minutes", type=int, default=45)
    parser.add_argument("--ci-red-minutes", type=int, default=30)
    parser.add_argument("--backlog-min", type=int, default=6)
    parser.add_argument("--cooldown-minutes", type=int, default=240)
    parser.add_argument("--dry-run", action="store_true")
    parser.add_argument("--test-push", action="store_true", help="Send a single live test push (bypasses dedupe).")
    args = parser.parse_args()

    repo = Path(args.repo).resolve()
    from pipeline_control import are_watchdog_alerts_enabled, get_pipeline_status

    if not args.test_push and not are_watchdog_alerts_enabled(repo):
        print(f"Watchdog: {get_pipeline_status(repo)} via ops/pipeline_control.json (0 alerts sent).")
        return 0

    state_path = Path(args.state_file)
    now_utc = datetime.now(timezone.utc)
    state = load_state(state_path)

    live = gather_live_inputs(repo, now_utc)
    candidates = evaluate_alerts(
        now_utc=now_utc,
        slug=live["slug"],
        open_counts=live["open_counts"],
        ready_counts=live.get("ready_counts"),
        lane_idle_minutes=live["lane_idle_minutes"],
        backlog_counts=live["backlog_counts"],
        latest_dev_run=live["latest_dev_run"],
        latest_char_run=live["latest_char_run"],
        apk_sha=live["apk_sha"],
        d3d_counts=live.get("d3d_counts"),
        d3d_backlog=live.get("d3d_backlog"),
        stall_minutes=args.stall_minutes,
        ci_red_minutes=args.ci_red_minutes,
        backlog_min=args.backlog_min,
        cooldown_minutes=args.cooldown_minutes,
    )

    to_send = [
        a
        for a in candidates
        if should_send(
            state,
            a["key"],
            now_utc,
            one_shot=bool(a["one_shot"]),
            cooldown_minutes=int(a["cooldown_minutes"]),
        )
    ]
    if args.test_push:
        to_send = [
            {
                "key": f"test-push:{now_utc.strftime('%Y%m%d%H%M%S')}",
                "priority": "high",
                "title": "GCA Control Test-Push",
                "body": "FCM Push über die neue Control-PWA funktioniert (auch im Standby).",
                "tags": ["white_check_mark"],
                "click": "https://mrlongnight.github.io/GrowCrafter_Academy/",
                "one_shot": True,
                "cooldown_minutes": 0,
            }
        ]

    topic = os.environ.get("NTFY_TOPIC", "").strip()
    fcm_sa_raw = os.environ.get("FCM_SERVICE_ACCOUNT_JSON", "").strip()
    fcm_device_token = os.environ.get("FCM_DEVICE_TOKEN", "").strip()
    fcm_sa: dict[str, Any] | None = None
    fcm_access_token: str | None = None
    if fcm_sa_raw and fcm_device_token:
        try:
            parsed_sa = json.loads(fcm_sa_raw)
            if isinstance(parsed_sa, dict) and parsed_sa.get("project_id") and parsed_sa.get("client_email") and parsed_sa.get("private_key"):
                fcm_sa = parsed_sa
        except json.JSONDecodeError:
            fcm_sa = None

    summary_lines = [f"Watchdog: {len(candidates)} candidate(s), {len(to_send)} new alert(s)."]
    sent_count = 0

    if not args.dry_run and fcm_sa and fcm_device_token and to_send:
        try:
            fcm_access_token = fetch_fcm_access_token(fcm_sa)
        except Exception as exc:
            summary_lines.append(f"- [FCM_AUTH_ERROR] {type(exc).__name__}")
            fcm_sa = None

    for alert in to_send:
        if args.dry_run or (not topic and not (fcm_sa and fcm_device_token)):
            mode = "DRY-RUN" if args.dry_run else "NO_CHANNEL"
            summary_lines.append(f"- [{mode}] {alert['priority']} | {alert['key']} | {alert['title']}")
            continue

        fcm_delivered = False
        delivered = False
        if fcm_sa and fcm_device_token and fcm_access_token:
            try:
                send_fcm(fcm_sa, fcm_device_token, alert, access_token=fcm_access_token)
                fcm_delivered = True
                delivered = True
                summary_lines.append(f"- [SENT_FCM] {alert['priority']} | {alert['key']} | {alert['title']}")
            except (urllib.error.URLError, TimeoutError, KeyError) as exc:
                summary_lines.append(f"- [FCM_ERROR] {alert['key']} | {type(exc).__name__}")

        if topic and not fcm_delivered:
            try:
                send_ntfy(topic, alert)
                delivered = True
                summary_lines.append(f"- [SENT_NTFY] {alert['priority']} | {alert['key']} | {alert['title']}")
            except (urllib.error.URLError, TimeoutError) as exc:
                summary_lines.append(f"- [NTFY_ERROR] {alert['key']} | {type(exc).__name__}")

        if delivered and not args.test_push:
            state.setdefault("sent", {})[alert["key"]] = now_utc.strftime("%Y-%m-%dT%H:%M:%SZ")
            sent_count += 1

    if not args.dry_run and sent_count > 0:
        save_state(state_path, state)

    output = "\n".join(summary_lines)
    print(output)
    gh_summary = os.environ.get("GITHUB_STEP_SUMMARY")
    if gh_summary:
        with Path(gh_summary).open("a", encoding="utf-8") as f:
            f.write("## OPS · Smart Watchdog (ntfy)\n\n" + output + "\n")
    return 0


if __name__ == "__main__":
    sys.exit(main())

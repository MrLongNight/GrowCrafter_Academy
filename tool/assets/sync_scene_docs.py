#!/usr/bin/env python3
"""Download only scene manifest/summary/layout documents and audit local/runtime scenes."""
from __future__ import annotations

import argparse
import datetime as dt
import json
import os
import re
import subprocess
import tempfile
from pathlib import Path
from typing import Any
from urllib.parse import quote

import requests

ROOT_FOLDER_ID = "1LCEfE12TT5wLepw6aqlqmcrJuBkD3yPb"
S08_FOLDER_ID = "1vov9oKKXZAclQNyD7powsxxQa86aBTQY"
SCENES = (
    "S01_growshop", "S02_seedshop", "S03_wohnzimmer",
    "S04_schlafzimmer_growzelt", "S05_stadtstrasse_01",
    "S06_stadtstrasse_02", "S07_balkon", "S08_stadtpark",
    "S09_job_lager", "S10_entsorgung",
)
API = "https://www.googleapis.com/drive/v3"


def drive_session() -> tuple[requests.Session, dict[str, str], str]:
    headers: dict[str, str] = {}
    api_key = os.environ.get("GOOGLE_DRIVE_API_KEY", "").strip()
    service_json = os.environ.get("GOOGLE_SERVICE_ACCOUNT_JSON", "").strip()
    if service_json:
        from google.auth.transport.requests import Request
        from google.oauth2.service_account import Credentials
        credentials = Credentials.from_service_account_info(
            json.loads(service_json),
            scopes=["https://www.googleapis.com/auth/drive.readonly"],
        )
        credentials.refresh(Request())
        headers["Authorization"] = f"Bearer {credentials.token}"
    # Match the established scene-import pipeline: credentials are preferred,
    # but missing credentials must fall back to rclone/gdown rather than abort.
    return requests.Session(), headers, api_key


def selected_drive_files(
    session: requests.Session, headers: dict[str, str], api_key: str,
    scene_id: str,
) -> list[dict[str, Any]]:
    """List only the selected scene subtree; S08 uses its established direct folder."""
    pending = [S08_FOLDER_ID] if scene_id == "S08_stadtpark" else [ROOT_FOLDER_ID]
    found_scene_folder = scene_id == "S08_stadtpark"
    selected: list[dict[str, Any]] = []
    while pending:
        folder_id = pending.pop()
        page_token = None
        while True:
            params: dict[str, str | int] = {
                "q": f"'{folder_id}' in parents and trashed = false",
                "pageSize": 1000,
                "fields": "nextPageToken,files(id,name,mimeType,modifiedTime)",
            }
            if api_key and "Authorization" not in headers:
                params["key"] = api_key
            if page_token:
                params["pageToken"] = page_token
            response = session.get(
                f"{API}/files", params=params, headers=headers, timeout=12,
            )
            response.raise_for_status()
            payload = response.json()
            for item in payload.get("files", []):
                name = item.get("name", "")
                if not isinstance(name, str) or not item.get("id"):
                    continue
                if item.get("mimeType") == "application/vnd.google-apps.folder":
                    if scene_id != "S08_stadtpark" and folder_id == ROOT_FOLDER_ID:
                        if name == scene_id:
                            found_scene_folder = True
                            pending.append(item["id"])
                    else:
                        pending.append(item["id"])
                    continue
                lower = name.casefold()
                is_manifest = "manifest" in lower and lower.endswith(".json")
                is_summary = "summary" in lower and lower.endswith(".md")
                is_layout = "layout" in lower and lower.endswith(".json")
                if is_manifest or is_summary or is_layout:
                    selected.append(item)
            page_token = payload.get("nextPageToken")
            if not page_token:
                break
    return selected if found_scene_folder else []


def newest(items: list[dict[str, Any]]) -> dict[str, Any] | None:
    return max(items, key=lambda x: x.get("modifiedTime", "")) if items else None


def download_bytes(
    session: requests.Session, headers: dict[str, str], api_key: str, file_id: str,
) -> bytes:
    params = {"alt": "media"}
    if api_key and "Authorization" not in headers:
        params["key"] = api_key
    response = session.get(
        f"{API}/files/{quote(file_id, safe='')}",
        params=params, headers=headers, timeout=15,
    )
    response.raise_for_status()
    return response.content


def atomic_write(path: Path, content: bytes) -> bool:
    path.parent.mkdir(parents=True, exist_ok=True)
    if path.is_file() and path.read_bytes() == content:
        return False
    with tempfile.NamedTemporaryFile(dir=path.parent, delete=False) as handle:
        handle.write(content)
        temporary = Path(handle.name)
    temporary.replace(path)
    return True


def sync_downloaded_files(scene_id: str, files: list[dict[str, Any]]) -> list[str]:
    destination = Path("game_assets/scenes") / scene_id
    changed: list[str] = []
    patterns = (
        ("manifest", lambda n: "manifest" in n.casefold() and n.casefold().endswith(".json"), "_manifest.json"),
        ("summary", lambda n: "summary" in n.casefold() and n.casefold().endswith(".md"), "_summary.md"),
        ("layout", lambda n: "layout" in n.casefold() and n.casefold().endswith(".json"), "_layout.json"),
    )
    for kind, pattern, suffix in patterns:
        source = newest([item for item in files if pattern(item.get("name", ""))])
        if source is None:
            continue
        source_path = source.get("path")
        if not isinstance(source_path, Path) or not source_path.is_file():
            continue
        target = destination / f"{scene_id}{suffix}"
        if kind == "layout" and target.is_file() and source.get("modifiedTime"):
            committed_at = subprocess.run(
                ["git", "log", "-1", "--format=%cI", "--", target.as_posix()],
                check=True, capture_output=True, text=True,
            ).stdout.strip()
            if committed_at:
                local_time = dt.datetime.fromisoformat(committed_at.replace("Z", "+00:00"))
            else:
                local_time = dt.datetime.fromtimestamp(target.stat().st_mtime, tz=dt.timezone.utc)
            remote_time = dt.datetime.fromisoformat(source["modifiedTime"].replace("Z", "+00:00"))
            if remote_time <= local_time:
                print(f"KEEP newer/equal repository layout: {target}")
                continue
        content = source_path.read_bytes()
        if kind in {"manifest", "layout"}:
            parsed = json.loads(content.decode("utf-8-sig"))
            if not isinstance(parsed, dict):
                raise ValueError(f"{source['name']}: JSON root must be an object")
        else:
            text = content.decode("utf-8-sig")
            if not text.strip():
                raise ValueError(f"{source['name']}: summary is empty")
            content = text.encode("utf-8")
        if atomic_write(target, content):
            changed.append(target.as_posix())
            print(f"UPDATED {kind}: {target} <= {source['name']}")
        else:
            print(f"UNCHANGED {kind}: {target}")
    return changed


def sync_scene(
    scene_id: str, session: requests.Session, headers: dict[str, str], api_key: str,
) -> list[str]:
    downloaded_files: list[dict[str, Any]] = []
    if not headers and not api_key:
        from sync_drive_transfer import _download

        with tempfile.TemporaryDirectory(prefix=f"scene-docs-{scene_id}-") as temporary:
            source_root = Path(temporary)
            folder_id = S08_FOLDER_ID if scene_id == "S08_stadtpark" else ROOT_FOLDER_ID
            _download(
                folder_id,
                source_root,
                scene_id,
                folder_is_scene=(scene_id == "S08_stadtpark"),
            )
            scene_root = source_root / scene_id
            if not scene_root.is_dir():
                raise RuntimeError(
                    f"Established Drive transfer pipeline did not create {scene_root}."
                )
            for path in scene_root.rglob("*"):
                if not path.is_file():
                    continue
                downloaded_files.append({
                    "name": path.name,
                    "path": path,
                    "modifiedTime": dt.datetime.fromtimestamp(
                        path.stat().st_mtime, tz=dt.timezone.utc
                    ).isoformat(),
                })
            changed = sync_downloaded_files(scene_id, downloaded_files)
            return changed

    files = selected_drive_files(session, headers, api_key, scene_id)
    # The API path has stable Drive modifiedTime metadata. Download and validate
    # each selected document here, retaining repository-layout precedence.
    destination = Path("game_assets/scenes") / scene_id
    changed: list[str] = []
    patterns = (
        ("manifest", lambda n: "manifest" in n.casefold() and n.casefold().endswith(".json"), "_manifest.json"),
        ("summary", lambda n: "summary" in n.casefold() and n.casefold().endswith(".md"), "_summary.md"),
        ("layout", lambda n: "layout" in n.casefold() and n.casefold().endswith(".json"), "_layout.json"),
    )
    for kind, pattern, suffix in patterns:
        source = newest([item for item in files if pattern(item.get("name", ""))])
        if source is None:
            continue
        target = destination / f"{scene_id}{suffix}"
        if kind == "layout" and target.is_file() and source.get("modifiedTime"):
            committed_at = subprocess.run(
                ["git", "log", "-1", "--format=%cI", "--", target.as_posix()],
                check=True, capture_output=True, text=True,
            ).stdout.strip()
            if committed_at:
                local_time = dt.datetime.fromisoformat(committed_at.replace("Z", "+00:00"))
            else:
                local_time = dt.datetime.fromtimestamp(target.stat().st_mtime, tz=dt.timezone.utc)
            remote_time = dt.datetime.fromisoformat(source["modifiedTime"].replace("Z", "+00:00"))
            if remote_time <= local_time:
                print(f"KEEP newer/equal repository layout: {target}")
                continue
        content = download_bytes(session, headers, api_key, source["id"])
        if kind in {"manifest", "layout"}:
            parsed = json.loads(content.decode("utf-8-sig"))
            if not isinstance(parsed, dict):
                raise ValueError(f"{source['name']}: JSON root must be an object")
        else:
            text = content.decode("utf-8-sig")
            if not text.strip():
                raise ValueError(f"{source['name']}: summary is empty")
            content = text.encode("utf-8")
        if atomic_write(target, content):
            changed.append(target.as_posix())
            print(f"UPDATED {kind}: {target} <= {source['name']}")
        else:
            print(f"UNCHANGED {kind}: {target}")
    return changed


def audit() -> tuple[str, bool, list[str]]:
    scene_root = Path("game_assets/scenes")
    runtime_root = Path("game_assets/runtime/scenes")
    discovered = {
        path.name for path in scene_root.iterdir()
        if path.is_dir() and re.match(r"^S\d{2}_", path.name)
    } if scene_root.is_dir() else set()
    scene_ids = sorted(set(SCENES) | discovered)
    rows = [
        "# Scene Docs Audit", "",
        f"Audit-Zeitpunkt: {dt.datetime.now(dt.timezone.utc).isoformat()}",
        "",
        "| Scene ID | manifest.json | summary.md | layout.json | Runtime WebPs vorhanden | Status |",
        "|---|---|---|---|---|---|",
    ]
    all_ok = True
    for scene_id in scene_ids:
        directory = scene_root / scene_id
        runtime_directory = runtime_root / scene_id
        states: dict[str, bool] = {}
        for kind, filename in (
            ("manifest", f"{scene_id}_manifest.json"),
            ("summary", f"{scene_id}_summary.md"),
            ("layout", f"{scene_id}_layout.json"),
        ):
            path = directory / filename
            valid = path.is_file() and path.stat().st_size > 0
            if valid and kind in {"manifest", "layout"}:
                try:
                    valid = isinstance(json.loads(path.read_text(encoding="utf-8-sig")), dict)
                except (OSError, UnicodeError, json.JSONDecodeError):
                    valid = False
            states[kind] = valid
        webps = list(runtime_directory.rglob("*.webp")) if runtime_directory.is_dir() else []
        runtime_ok = bool(webps)
        complete = all(states.values()) and runtime_ok
        all_ok = all_ok and complete
        mark = lambda value: "✅" if value else "❌"
        status = "✅ VOLLSTÄNDIG" if complete else "❌ UNVOLLSTÄNDIG"
        rows.append(
            f"| {scene_id} | {mark(states['manifest'])} | {mark(states['summary'])} | "
            f"{mark(states['layout'])} | {mark(runtime_ok)} ({len(webps)}) | {status} |"
        )
    rows += [
        "", "Hinweis: Runtime-WebP-Prüfung zählt vorhandene .webp-Dateien rekursiv "
        "unter game_assets/runtime/scenes/<SCENE_ID>/.",
    ]
    report = "\n".join(rows) + "\n"
    scene_root.mkdir(parents=True, exist_ok=True)
    (scene_root / "SCENE_DOCS_AUDIT.md").write_text(report, encoding="utf-8")
    summary_path = os.environ.get("GITHUB_STEP_SUMMARY")
    if summary_path:
        with Path(summary_path).open("a", encoding="utf-8") as handle:
            handle.write(report)
    return report, all_ok


def register_flutter_assets(paths: list[str]) -> bool:
    pubspec = Path("pubspec.yaml")
    content = pubspec.read_text(encoding="utf-8")
    existing = set(re.findall(r"^\s*-\s+([^\s#]+)\s*$", content, re.M))
    missing = sorted(set(paths) - existing)
    if not missing:
        return False
    flutter_pos = content.find("\nflutter:\n")
    position = content.find("  assets:\n", flutter_pos)
    if flutter_pos < 0 or position < 0:
        raise RuntimeError("Could not locate flutter: assets: in pubspec.yaml")
    insertion = position + len("  assets:\n")
    lines = "".join(f"    - {path}\n" for path in missing)
    pubspec.write_text(content[:insertion] + lines + content[insertion:], encoding="utf-8")
    return True


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--scene-filter", default="ALL")
    parser.add_argument("--commit-downloaded", choices=("true", "false"), default="true")
    args = parser.parse_args()
    selected = SCENES if args.scene_filter.upper() == "ALL" else (args.scene_filter,)
    invalid = sorted(set(selected) - set(SCENES))
    if invalid:
        raise SystemExit(f"Unknown scene ID(s): {', '.join(invalid)}")

    session, headers, api_key = drive_session()
    changed: list[str] = []
    for scene_id in selected:
        changed.extend(sync_scene(scene_id, session, headers, api_key))
    _, audit_ok = audit()
    pubspec_changed = register_flutter_assets(
        [path for path in changed if path.endswith(("_manifest.json", "_layout.json"))]
    )
    if args.commit_downloaded == "true" and changed:
        subprocess.run(["git", "config", "user.name", "github-actions[bot]"], check=True)
        subprocess.run(["git", "config", "user.email", "41898282+github-actions[bot]@users.noreply.github.com"], check=True)
        stage = changed + ["game_assets/scenes/SCENE_DOCS_AUDIT.md"]
        if pubspec_changed:
            stage.append("pubspec.yaml")
        subprocess.run(["git", "add", "--", *stage], check=True)
        staged = subprocess.run(["git", "diff", "--cached", "--quiet"])
        if staged.returncode == 1:
            subprocess.run(["git", "commit", "-m", "Sync scene documentation from Google Drive"], check=True)
            subprocess.run(["git", "push", "origin", "main"], check=True)
        elif staged.returncode != 0:
            raise RuntimeError("Could not inspect staged changes.")
    print(f"Changed text documents: {len(changed)}")
    print(f"Scene documentation/runtime audit: {'PASS' if audit_ok else 'INCOMPLETE'}")
    if not audit_ok:
        print("::warning::One or more scenes are missing valid documentation or runtime WebP assets.")
    return 0


if __name__ == "__main__":
    try:
        raise SystemExit(main())
    except Exception as error:
        print(f"::error::{type(error).__name__}: {error}")
        raise

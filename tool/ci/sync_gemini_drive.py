#!/usr/bin/env python3
"""Build and synchronize a compact, current Gemini context snapshot to Google Drive."""
from __future__ import annotations

import hashlib
import io
import json
import os
import subprocess
import sys
import zipfile
from pathlib import Path, PurePosixPath
from typing import Any
from urllib.parse import quote

import requests
from google.auth.transport.requests import Request
from google.oauth2.service_account import Credentials

MAX_ARCHIVE_BYTES = 95 * 1024 * 1024
MANAGED_BY = "growcrafter-gemini-context-sync"
DRIVE_API = "https://www.googleapis.com/drive/v3"
TEXT_SUFFIXES = {
    ".dart", ".py", ".yml", ".yaml", ".json", ".md", ".txt", ".toml",
    ".xml", ".gradle", ".properties", ".sh", ".kt", ".java", ".swift",
    ".html", ".css", ".js", ".ts", ".sql", ".arb", ".lock", ".cfg",
}
ROOT_FILES = {
    "README.md", "CHANGELOG.md", "agents.md", "pubspec.yaml", "pubspec.lock",
    "analysis_options.yaml", "Makefile", "Gemfile", "Podfile",
}
ALLOWED_ROOT_DIRS = {
    ".github", "docs", "lib", "tool", "tools", "test", "test_journeys",
    "integration_test", "android", "ios", "web", "game_assets",
}
DENIED_PARTS = {
    ".git", ".dart_tool", "build", "node_modules", ".idea", ".gradle",
    "coverage", "_transfer_logs", "_inbox_unmapped",
}
DENIED_SUFFIXES = {
    ".png", ".jpg", ".jpeg", ".webp", ".gif", ".bmp", ".tif", ".tiff",
    ".psd", ".ai", ".svgz", ".mp3", ".wav", ".ogg", ".m4a", ".flac",
    ".mp4", ".mov", ".zip", ".7z", ".rar", ".apk", ".aab", ".so",
    ".dylib", ".dll", ".exe", ".class", ".jar", ".keystore", ".p12",
    ".pem", ".pfx",
}


def is_candidate(raw_path: str) -> bool:
    path = PurePosixPath(raw_path)
    if path.is_absolute() or ".." in path.parts or not path.parts:
        return False
    if any(part in DENIED_PARTS for part in path.parts):
        return False
    name = path.name
    lowered = name.casefold()
    if lowered.startswith(".env") or lowered in {
        "credentials.json", "service-account.json", "id_rsa", "id_ed25519",
        "secrets.yaml", "secrets.yml",
    }:
        return False
    if path.suffix.casefold() in DENIED_SUFFIXES:
        return False
    if len(path.parts) == 1:
        return name in ROOT_FILES
    if path.parts[0] not in ALLOWED_ROOT_DIRS:
        return False
    # game_assets can be very large: retain only textual manifests and docs.
    if path.parts[0] == "game_assets" and path.suffix.casefold() not in {
        ".json", ".md", ".yaml", ".yml", ".txt",
    }:
        return False
    return path.suffix.casefold() in TEXT_SUFFIXES or name in {
        "Dockerfile", "Makefile", "Podfile", "Gemfile",
    }


def tracked_files(repository: Path) -> list[Path]:
    result = subprocess.run(
        ["git", "ls-files", "-z"], cwd=repository, check=True,
        capture_output=True,
    )
    paths = [
        repository / raw.decode("utf-8")
        for raw in result.stdout.split(b"\0") if raw
        and is_candidate(raw.decode("utf-8"))
    ]
    return sorted(path for path in paths if path.is_file())


def build_archive(repository: Path, destination: Path) -> dict[str, Any]:
    files = tracked_files(repository)
    if not files:
        raise RuntimeError("The allowlist selected no tracked project files.")
    manifest: list[dict[str, Any]] = []
    destination.parent.mkdir(parents=True, exist_ok=True)
    with zipfile.ZipFile(
        destination, "w", compression=zipfile.ZIP_DEFLATED, compresslevel=6
    ) as archive:
        for path in files:
            relative = path.relative_to(repository).as_posix()
            content = path.read_bytes()
            # Git LFS pointer files are not useful context and can mislead Gemini.
            if content.startswith(b"version https://git-lfs.github.com/spec/v1\n"):
                continue
            archive.writestr(relative, content)
            manifest.append({
                "path": relative,
                "size_bytes": len(content),
                "sha256": hashlib.sha256(content).hexdigest(),
            })
        archive.writestr(
            "GEMINI_SNAPSHOT_MANIFEST.json",
            json.dumps({
                "schema_version": 1,
                "repository": "MrLongNight/GrowCrafter_Academy",
                "files": manifest,
                "file_count": len(manifest),
            }, ensure_ascii=False, indent=2) + "\n",
        )
    size = destination.stat().st_size
    if size > MAX_ARCHIVE_BYTES:
        destination.unlink(missing_ok=True)
        raise RuntimeError(
            f"Snapshot is {size} bytes; limit is {MAX_ARCHIVE_BYTES} bytes (95 MiB). "
            "Reduce the allowlist rather than uploading an oversized archive."
        )
    return {"file_count": len(manifest), "archive_bytes": size}


def drive_session(service_account_json: str) -> requests.Session:
    credentials = Credentials.from_service_account_info(
        json.loads(service_account_json),
        scopes=["https://www.googleapis.com/auth/drive"],
    )
    credentials.refresh(Request())
    session = requests.Session()
    session.headers.update({"Authorization": f"Bearer {credentials.token}"})
    return session


def sync_archive(session: requests.Session, folder_id: str, archive_path: Path) -> dict[str, Any]:
    query = (
        f"'{folder_id}' in parents and trashed = false and "
        f"appProperties has {{ key='managed_by' and value='{MANAGED_BY}' }}"
    )
    response = session.get(
        f"{DRIVE_API}/files",
        params={
            "q": query,
            "pageSize": 100,
            "fields": "files(id,name,modifiedTime,appProperties)",
            "supportsAllDrives": "true",
            "includeItemsFromAllDrives": "true",
        },
        timeout=30,
    )
    response.raise_for_status()
    existing = response.json().get("files", [])
    metadata = {
        "name": "GrowCrafter_Academy_Gemini_Context.zip",
        "mimeType": "application/zip",
        "appProperties": {"managed_by": MANAGED_BY},
    }
    target = next((item for item in existing if item.get("name") == metadata["name"]), None)
    endpoint = (
        f"{DRIVE_API}/files/{quote(target['id'], safe='')}"
        if target else f"{DRIVE_API}/files"
    )
    method = session.patch if target else session.post
    if not target:
        metadata["parents"] = [folder_id]
    with archive_path.open("rb") as handle:
        upload = method(
            endpoint,
            params={"uploadType": "multipart", "supportsAllDrives": "true"},
            data={"metadata": json.dumps(metadata)},
            files={"file": (archive_path.name, handle, "application/zip")},
            timeout=(30, 300),
        )
    upload.raise_for_status()
    uploaded = upload.json()
    # Remove only duplicate archives carrying this script's ownership marker.
    # No other file in the user's Drive folder is ever touched.
    deleted: list[str] = []
    for stale in existing:
        if stale.get("id") != uploaded.get("id") and stale.get("id"):
            deletion = session.delete(
                f"{DRIVE_API}/files/{quote(stale['id'], safe='')}",
                params={"supportsAllDrives": "true"},
                timeout=30,
            )
            deletion.raise_for_status()
            deleted.append(stale["id"])
    return {
        "file_id": uploaded.get("id"),
        "name": uploaded.get("name", metadata["name"]),
        "duplicates_deleted": len(deleted),
    }


def main() -> int:
    folder_id = os.environ.get("GEMINI_DRIVE_FOLDER_ID", "").strip()
    service_json = os.environ.get("GOOGLE_SERVICE_ACCOUNT_JSON", "").strip()
    if not folder_id or not service_json:
        print(
            "::warning::Gemini Drive sync skipped: configure repository variable "
            "GEMINI_DRIVE_FOLDER_ID and secret GOOGLE_SERVICE_ACCOUNT_JSON."
        )
        return 0
    repository = Path(os.environ.get("GITHUB_WORKSPACE", ".")).resolve()
    archive_path = repository / "build" / "gemini-context" / "GrowCrafter_Academy_Gemini_Context.zip"
    try:
        summary = build_archive(repository, archive_path)
        result = sync_archive(drive_session(service_json), folder_id, archive_path)
        print(
            "Gemini Drive snapshot synchronized: "
            f"{summary['file_count']} files, {summary['archive_bytes']} bytes, "
            f"Drive file {result.get('file_id')}, "
            f"duplicate managed archives removed: {result['duplicates_deleted']}."
        )
        return 0
    except Exception as exc:
        print(f"::error::Gemini Drive snapshot failed: {type(exc).__name__}: {exc}")
        return 1


if __name__ == "__main__":
    sys.exit(main())
